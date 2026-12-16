"""Export non-content Codex session metadata for the CivicOS evidence pack."""

import csv
import glob
import hashlib
import json
import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE = Path.home() / ".codex" / "sessions"
OUT = ROOT / "evidence" / "codex-session-metadata.csv"
MESSAGES = ROOT / "evidence" / "codex-message-metadata.csv"
FIELDS = [
    "session", "turn", "started_utc", "completed_utc", "model", "effort",
    "input_tokens", "cached_input_tokens", "output_tokens",
    "reasoning_output_tokens", "total_tokens", "assistant_messages",
    "user_messages", "tool_calls", "capabilities", "status",
]


def opaque(value: str) -> str:
    return hashlib.sha256(value.encode()).hexdigest()[:12]


rows = []
messages = []
for filename in glob.glob(str(SOURCE / "**" / "*.jsonl"), recursive=True):
    with open(filename, encoding="utf-8") as stream:
        try:
            first = json.loads(next(stream))
        except (StopIteration, json.JSONDecodeError):
            continue
        meta = first.get("payload", {})
        if not str(meta.get("cwd", "")).startswith(str(ROOT)):
            continue
        session = opaque(meta.get("id", filename))
        turns = {}
        capabilities = {}
        active = None
        for line in stream:
            try:
                item = json.loads(line)
            except json.JSONDecodeError:
                continue
            kind = item.get("type")
            payload = item.get("payload", {})
            event = payload.get("type")
            turn_id = payload.get("turn_id")
            if kind == "turn_context" and turn_id:
                active = turn_id
                row = turns.setdefault(turn_id, {field: "" for field in FIELDS})
                row.update(session=session, turn=opaque(turn_id), model=payload.get("model", ""), effort=payload.get("effort", ""))
            elif kind == "event_msg" and event == "task_started" and turn_id:
                active = turn_id
                row = turns.setdefault(turn_id, {field: "" for field in FIELDS})
                row.update(session=session, turn=opaque(turn_id), started_utc=item.get("timestamp", ""), status="started")
            elif kind == "event_msg" and event == "task_complete" and turn_id:
                row = turns.setdefault(turn_id, {field: "" for field in FIELDS})
                row.update(completed_utc=item.get("timestamp", ""), status="completed")
            elif kind == "token_usage_record" and turn_id:
                row = turns.setdefault(turn_id, {field: "" for field in FIELDS})
                usage = payload.get("turn_token_usage", {})
                for field in ("input_tokens", "cached_input_tokens", "output_tokens", "reasoning_output_tokens", "total_tokens"):
                    row[field] = max(int(row[field] or 0), int(usage.get(field, 0)))
            elif kind == "response_item" and active in turns:
                row = turns[active]
                if event == "message" and payload.get("role") in ("assistant", "user"):
                    key = payload["role"] + "_messages"
                    row[key] = int(row[key] or 0) + 1
                    messages.append({"session": session, "turn": opaque(active),
                                     "timestamp_utc": item.get("timestamp", ""),
                                     "message": opaque(payload.get("id", "")),
                                     "role": payload["role"]})
                elif event in ("function_call", "custom_tool_call"):
                    row["tool_calls"] = int(row["tool_calls"] or 0) + 1
                    names = set(re.findall(r"tools\.([A-Za-z][A-Za-z0-9_]*)", str(payload.get("input", ""))))
                    names.add(str(payload.get("name", "unknown")))
                    capabilities.setdefault(active, set()).update(names)
        for turn_id, row in turns.items():
            row["capabilities"] = ";".join(sorted(capabilities.get(turn_id, set())))
        rows.extend(turns.values())

rows.sort(key=lambda row: (row["started_utc"], row["session"], row["turn"]))
with OUT.open("w", newline="", encoding="utf-8") as stream:
    writer = csv.DictWriter(stream, fieldnames=FIELDS)
    writer.writeheader()
    writer.writerows(rows)
with MESSAGES.open("w", newline="", encoding="utf-8") as stream:
    writer = csv.DictWriter(stream, fieldnames=["session", "turn", "timestamp_utc", "message", "role"])
    writer.writeheader()
    writer.writerows(messages)
print(f"Exported {len(rows)} turn metadata rows to {OUT}")
print(f"Exported {len(messages)} message metadata rows to {MESSAGES}")
