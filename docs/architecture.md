# Architecture

Flutter Web and FastAPI share one origin. FastAPI mounts the compiled web
application after registering API routes. SQLite stores property profiles,
extracted fields, workflow progress and the synthetic approval. The checked-in
demonstration rules are the source of the offline archives.

The compiler validates source excerpts against known synthetic clauses, then
returns candidates. Approval persists an immutable decision with a timestamp
and archive checksum. The evaluator receives an as-of date, selects an
effective rule version, normalizes units and returns clause-linked outcomes.
A separate geometry calculation describes the envelope implied by supplied
dimensions. RegulationDiff compares clauses and evaluates both packages against
each matching profile.

The optional HTTPX OpenAI adapter accepts a built-in synthetic excerpt. Its
strict response schema constrains extracted values and the Rule model validates
the candidate. It has no route in the local API and does not participate in
fixture approval. Local SQL storage and one server process keep operational
overhead small. Authentication and reviewed regulatory content are gates for
a real deployment.
