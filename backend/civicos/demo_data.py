"""Build and refresh the fictional SQLite demonstration workspace."""

from contextlib import closing
from datetime import UTC, datetime
from pathlib import Path
from sqlite3 import connect
from tempfile import NamedTemporaryFile
from uuid import NAMESPACE_URL, uuid4, uuid5

from sqlalchemy import delete, insert

from . import store
from .property import MEASUREMENT_FIELDS, PropertyInput
from .rules import Fact

# Images are illustrative. The Flutter client maps these keys to bundled assets.
LISTINGS = [
    {
        "title": title,
        "region": region,
        "district": district,
        "journey": journey,
        "details": details,
        "price": price,
        "summary": summary,
    }
    for title, region, district, journey, details, price, summary in [
        (
            "Jasmine Grove Plot",
            "andhra",
            "guntur",
            "build",
            "120 m² · 10 × 12 m residential plot",
            "₹28 lakh",
            "A rectangular plot with an 8 m approach road. Use the land purchase checklist to practice comparing parcel details before planning a home.",
        ),
        (
            "Tamarind Court Plot",
            "andhra",
            "guntur",
            "build",
            "144 m² · 9 × 16 m residential plot",
            "₹34 lakh",
            "A narrower approach road makes this a useful example of what to verify during a site visit.",
        ),
        (
            "Deccan Terrace Flat",
            "telangana",
            "hyderabad",
            "flat",
            "2 bedrooms · 1,180 sq ft",
            "₹68 lakh",
            "A sample apartment purchase. Follow the checklist for project details, handover documents and the ownership record.",
        ),
        (
            "Riverstone Balcony Flat",
            "andhra",
            "guntur",
            "flat",
            "3 bedrooms · 1,460 sq ft",
            "₹76 lakh",
            "A sample resale apartment. Practice organizing the sale record, association paperwork and handover checks.",
        ),
        (
            "Courtyard House",
            "andhra",
            "guntur",
            "house",
            "3 bedrooms · 1,750 sq ft",
            "₹92 lakh",
            "A finished home scenario. Use the checklist to compare approval and occupancy records with the property details.",
        ),
        (
            "Neem Veranda House",
            "telangana",
            "hyderabad",
            "house",
            "3 bedrooms · 1,620 sq ft",
            "₹1.08 crore",
            "A sample completed home. Explore the paperwork for a site visit, registration and transfer of local accounts.",
        ),
    ]
]

PARTNERS = [
    # Name, role, state, status, and the fictional service users can try.
    (
        "Asha · Jasmine Records Desk",
        "captain",
        "andhra",
        "verified",
        "Guntur ownership records, pickup planning and document handover.",
    ),
    (
        "Ravi · Tamarind Field Desk",
        "captain",
        "andhra",
        "verified",
        "Guntur plot paperwork and coordination with the demo engineering desk.",
    ),
    (
        "Nila · Deccan Records Desk",
        "captain",
        "telangana",
        "verified",
        "Hyderabad apartment purchase checklists and handover coordination.",
    ),
    (
        "Kiran · Neem Field Desk",
        "captain",
        "telangana",
        "verified",
        "Hyderabad completed-home records and simulated pickup tracking.",
    ),
    (
        "Sahana · Greenline Civil Studio",
        "engineer",
        "andhra",
        "verified",
        "Plot dimensions, setback sketches and questions for an on-site survey.",
    ),
    (
        "Dev · Courtyard Plans Studio",
        "engineer",
        "andhra",
        "verified",
        "Construction proposal measurements and preliminary drawing review.",
    ),
    (
        "Meera · Deccan Civil Studio",
        "engineer",
        "telangana",
        "verified",
        "Apartment plan and handover drawing review for the fictional listing.",
    ),
    (
        "Ila · Parcel Ledger Desk",
        "intermediary",
        "andhra",
        "verified",
        "Compare fictional plot references and prepare questions for the registrar.",
    ),
    (
        "Arun · Deccan Transfer Desk",
        "intermediary",
        "telangana",
        "verified",
        "Organize apartment resale and completed-home transfer records.",
    ),
    (
        "Leela · Riverstone Home Desk",
        "banker",
        "andhra",
        "verified",
        "Walk through an example home-loan paperwork checklist.",
    ),
    (
        "Kabir · Terrace Home Desk",
        "banker",
        "telangana",
        "verified",
        "Explain the documents a sample lender might ask an apartment buyer to prepare.",
    ),
    (
        "Sara · Sample Loan Desk",
        "facilitator",
        "andhra",
        "verified",
        "Help a demo buyer organize the paperwork for a loan appointment.",
    ),
    (
        "Mira · Deccan Loan Desk",
        "facilitator",
        "telangana",
        "verified",
        "Organize the fictional income and purchase documents used in the loan journey.",
    ),
    (
        "Tara · New Field Desk",
        "captain",
        "andhra",
        "pending",
        "Sample captain application ready for a review decision.",
    ),
    (
        "Naveen · Plan Review Desk",
        "engineer",
        "telangana",
        "pending",
        "Sample engineering application with an example portfolio.",
    ),
    (
        "Rohan · Sample Transfer Desk",
        "intermediary",
        "andhra",
        "rejected",
        "Example declined application for the admin review history.",
    ),
]


def seed_records(generation: str) -> list[dict]:
    from .api import PartnerApplication, amendment_candidate, document_entry

    rows: list[dict] = []

    def add(kind: str, id_: str, body: dict) -> None:
        rows.append({"kind": kind, "id": id_, "body": body})

    add("workspace", "generation", {"id": generation})
    for index, listing in enumerate(LISTINGS):
        add("listing", f"{index:02}", listing)

    for name, role, region, status, summary in PARTNERS:
        id_ = uuid5(NAMESPACE_URL, f"civicos/demo/partner/{name}").hex
        application = PartnerApplication.model_validate(
            {
                "name": name,
                "role": role,
                "region": region,
                "identity": "governmentId",
                "work": None if role == "captain" else "portfolio",
            }
        )
        add(
            "partner",
            id_,
            {
                **application.model_dump(),
                "id": id_,
                "status": status,
                "summary": summary,
                "catalog_entry": status == "verified",
            },
        )

    scenarios = [
        ("Jasmine Grove · Checks met", 10, 12, 120, 8, "3.2", False),
        ("Tamarind Court · Narrow road", 9, 16, 144, 5, "3.0", False),
        ("Riverstone Plot · Setback change", 10, 15, 150, 8, "2.5", False),
        ("Neem Lane · Records disagree", 11, 14, 154, 7, "3.0", True),
        ("Orchard Walk · Road width missing", 10, 14, 140, None, "3.0", False),
    ]
    for number, (name, width, depth, area, road, front, conflict) in enumerate(
        scenarios, start=1
    ):
        unique = uuid5(
            NAMESPACE_URL, f"civicos/demo/{generation}/property/{number}"
        ).hex
        id_ = f"{number:02x}{unique[2:]}"
        measures = {
            "width": width,
            "depth": depth,
            "plot_area": area,
            "road_width": road,
            "front": front,
            "rear": "1.5",
            "left": "1.2",
            "right": "1.2",
            "height": "8.5",
            "floors": 2,
            "footprint": 55,
            "floor_area": 98,
        }
        profile = PropertyInput(
            name=name,
            jurisdiction="guntur_demo",
            facts={
                field: Fact.model_validate(
                    {
                        "value": value,
                        "unit": MEASUREMENT_FIELDS[field],
                        "provenance": "user_declared",
                    }
                )
                for field, value in measures.items()
                if value is not None
            },
        )
        add("property", id_, {"id": id_, "profile": profile.model_dump(mode="json")})
        for doc_name, doc_area, day in (
            ("DEED", area, "2026-02-10"),
            ("TAX", area + 8 if conflict else area, "2026-03-16"),
        ):
            entry = document_entry(
                f"SYNTHETIC CIVICOS {doc_name}\n"
                f"property_reference: CIVIC-DEMO-{number:02}\n"
                f"survey_number: DEMO-GNT-{number:02}\n"
                f"plot_area: {doc_area} m2\n"
                f"document_date: {day}\n"
                f"registration_reference: DEMO-{doc_name}-{number:02}"
            )
            if doc_name == "DEED" and number == 1:
                entry["confirmed"] = [
                    "property_reference",
                    "survey_number",
                    "plot_area",
                ]
            add(f"document:{id_}", entry["id"], entry)
        if number in (1, 3, 4):
            add(f"progress:{id_}", "collect", {"step": "collect"})
        if number == 1:
            add(f"progress:{id_}", "compare", {"step": "compare"})

    add("candidate", "front-v2", amendment_candidate().model_dump(mode="json"))
    return rows


def reset_database() -> tuple[Path, Path, list[dict]]:
    """Back up the current SQLite file and replace its records in one transaction."""
    database = store.engine.url.database
    if (
        store.engine.url.get_backend_name() != "sqlite"
        or not database
        or database == ":memory:"
    ):
        raise ValueError("Demo reset requires a local SQLite database file")
    path = Path(database).resolve()
    rows = seed_records(uuid4().hex)
    store.initialize()
    stamp = datetime.now(UTC).strftime("%Y%m%dT%H%M%SZ")
    with store.engine.begin() as connection:
        connection.exec_driver_sql("BEGIN IMMEDIATE")
        with NamedTemporaryFile(
            dir=path.parent,
            prefix=f"{path.stem}.backup-{stamp}-",
            suffix=".sqlite",
            delete=False,
        ) as file:
            backup = Path(file.name)
        try:
            with (
                closing(connect(path)) as source,
                closing(connect(backup)) as destination,
            ):
                source.backup(destination)
        except Exception:
            backup.unlink(missing_ok=True)
            raise
        connection.execute(delete(store.records))
        connection.execute(insert(store.records), rows)
    return path, backup, rows
