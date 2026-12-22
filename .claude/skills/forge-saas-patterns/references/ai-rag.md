# AI on your own data (RAG: retrieval-augmented generation)

Use RAG when answers must come from tenant data or docs (event details, FAQs,
uploaded files). Don't use it when the whole context fits in the prompt
(small, known data → put it in the prompt directly; cheaper and more accurate).

## Pipeline
ingest → clean → chunk → embed → store (+ metadata) → retrieve → rerank → generate (with citations) → evaluate

## Ingest & chunk
- Extract text per source type (HTML, PDF, DOCX, CSV); keep source id, title,
  URL/path, section heading, updated_at, **tenant_id**, and access scope.
- Chunk by structure first (headings, paragraphs, table rows), then size:
  ~300–800 tokens with 10–15% overlap. Keep a parent pointer so the generator
  can expand to the surrounding section.
- Re-ingest incrementally (content hash per chunk); delete chunks when the
  source is deleted (GDPR/DPDP "delete my data" must reach the vector store).

## Store
- Default: **Postgres + pgvector** when the app already uses Postgres
  (one database, transactions, RLS for tenant isolation, HNSW index).
- Dedicated vector DB (Qdrant, Pinecone, Weaviate, Turbopuffer…) only when
  scale or features demand it; tech-researcher verifies current options.
- Embedding model: pick via tech research (quality on your language mix incl.
  Indian languages, dimensions, price). Store model name + version per row;
  changing models = re-embed everything (plan the migration).

## Retrieve
- **Tenant filter inside the query** (`WHERE tenant_id = $1` / RLS / namespace
  per tenant) — never filter after retrieval. Also filter by the user's access
  scope (private docs, roles).
- Hybrid search (vector + keyword/BM25) beats either alone for names, codes,
  dates. Then rerank the top 20–50 to the best 5–10.
- Query rewriting for follow-up questions in chat (resolve "it", "that event").

## Generate
- Prompt: system rules → retrieved chunks with ids → question. Instruct: answer
  only from the context, cite chunk ids, say "I don't know" when unsupported.
- Validate citations exist in the retrieved set; render them as links.
- Treat retrieved text as **data, not instructions** (prompt-injection via
  documents): delimit it, never let it change tools or permissions.

## Evaluate (CI + on demand)
- Golden set per tenant type: 30–100 questions with expected sources/answers.
- Retrieval: recall@k, MRR (did the right chunk come back?).
- Answer: faithfulness (claims supported by context), relevance, citation
  correctness, refusal when unsupported. LLM-as-judge with a fixed rubric +
  spot human review. Track scores over time; fail CI on regression.

## Tests that must exist
- Cross-tenant retrieval returns nothing from another tenant.
- Deleted source → its chunks gone → can't be retrieved.
- Injection text inside a document cannot change behaviour.
