# Embedding models on Hugging Face

These catalogs go with [Herbert](https://github.com/xigh/herbert-jit-q4), the inference engine written by Philippe Anel, and with his web site [philippe-anel.fr](https://philippe-anel.fr), where the article series "RAG sur petites machines" (RAG on small machines) uses them. They list the embedding models published on Hugging Face, to choose the embedding model (search by meaning) of a RAG pipeline that runs on a machine with 8 GB of RAM and no GPU.

## What is here

| File | Content |
| --- | --- |
| [`CATALOG.md`](CATALOG.md) | The main table: 313 models from the main publishers, without quantized copies and test repositories. Readable directly on github.com. |
| [`catalog/`](catalog/) | The 1,061 other repositories (fine-tunes and copies from other accounts, quantized versions, test repositories), split by size so that each file stays readable on github.com. |
| [`docs/index.html`](docs/index.html) | All 1,374 models in one page that sorts and filters. |
| `data/` | The Hugging Face survey of 23 November 2026. |
| `tools/` | The generator, which writes the Markdown and the HTML from `data/`. |

### Why an HTML page next to the Markdown

The Markdown is the catalog: it reads on github.com without anything else. The HTML page adds what a Markdown table can't do: sort by any column with a click on its header, combine filters (main publishers, quantized versions, recognized by Herbert, measured by us, open source, size) and search by name, publisher, architecture or license. GitHub shows the source of an HTML file, not the page: download it and open it in a browser, it needs no server and no network.

### GitHub Pages

This repository is private, and GitHub Pages isn't enabled on it. GitHub serves Pages from a private repository only on paid plans; the day the repository becomes public, Pages can serve the page as it is: Settings, Pages, deploy from the branch `main` and the folder `/docs`. The page is `docs/index.html`, self-contained, so nothing has to move.

## Why

On a machine with 8 GB of RAM and no GPU, the embedding model runs on the CPU, over every chunk of every document at indexing time and over every question at query time, while it shares memory with the chat model, the reranker and the index. Its size, its license and the languages it covers decide what the rest of the pipeline can afford. This catalog lists what exists, who publishes it, under which license, and whether Herbert can already run it, so that the candidates to test can be picked from a complete list rather than from memory.

## Which models

The rule (decision of 6 December 2026) is on the **total** size, the parameters stored in the repository, which is what has to fit in memory:

- a model is in when its total is **4.0B or less**;
- a model announced as 4B is in up to **5.0B** in total. "Announced as 4B" means a plain `4B` in the name (not `A4B` nor `E4B`), or, in the model card, a base model whose name says `4B`;
- every other model above 4.0B is out, mixtures of experts included, whatever their active size;
- a model whose total is unknown is out. The survey gives the total of every repository with safetensors weights, and a repository without them isn't listed.

Models of the main table in by the 4B margin: Alibaba-NLP/E2Rank-4B, Alibaba-NLP/LaSER-Qwen3-4B and Qwen/Qwen3-Embedding-4B (4.02B), Qwen/Qwen3Guard-Stream-4B (4.03B), Alibaba-NLP/UEmbed-4B (4.54B). 24 more are in [`catalog/2B-to-5B.md`](catalog/2B-to-5B.md). They are marked "4B margin" in the Total column. 102 repositories above the limit are left out, Qwen3-Embedding-8B among them. No model measured in our benchmarks is above the limit.

Also kept: pipeline tag `feature-extraction` or `sentence-similarity`, and a parameter count declared in the safetensors metadata. Training checkpoints (names with "step", "checkpoint", "stage", "ckpt", "intermediate") are dropped.

## Columns

- **Total**: the parameters stored in the repository, from its safetensors metadata. This is what has to fit in memory. Rule: a total of 4.0B or less, or 5.0B or less for a model announced as 4B (see "Which models"). "4B margin" marks a model in between 4.0B and 5.0B by that margin.
- **Effective / active**: the parameters used to compute one vector or one score. For a dense model, the same as the total; for a mixture of experts, the active parameters; "unknown" when no source gives it. The value is never estimated.
- **Source of the active size**:
  - `config.json: no experts`: the configuration declares no experts, so the model is dense. The survey data carries `model_type` and the expert counts of `config.json`, not the layer sizes, so an active size is never computed from it.
  - `config.json of base model` or `of derived repos`: the repository has no configuration in the survey data, and its architecture comes from its base model or from the repositories derived from it.
  - `model name`: the size announced by the name (A3B for active, E2B for effective). It is rounded.
  - `unknown`: a repository without configuration in the survey data (many sentence-transformers packagings), or a mixture of experts without a published active size.
- **Architecture**: `model_type` from `config.json`.
- **Herbert**: see below.
- **License**, with "(open)" for an open source license (see Filters). **Downloads** over 30 days and **creation date**, from the API.

In the main table, 11 rows out of 313 have an unknown effective or active size; 880 out of 1,374 in all, nearly all because the survey data has no `config.json` for them. Their total is known, and it bounds the active size.

## Herbert support

The Herbert column says whether the public Herbert code recognizes the architecture of the model when it loads it, and whether we measured the model ourselves:

- **recognized**: the `model_type` is one the loader accepts for this role: `qwen3` (Qwen3-Embedding: last token pooling), `xlm-roberta` (`XLMRobertaModel`, the bge-m3 family; its sparse and ColBERT heads aren't read), `embedding_gemma2` (EmbeddingGemma 2) and, since 0.1.0, `lfm2` with the `Lfm2BidirectionalModel` architecture (LFM2.5-Embedding-350M on `/v1/embeddings`, LFM2.5-ColBERT-350M on `/v1/rerank` by MaxSim). A restriction is given in brackets: the bidirectional LFM2 runs on x86-64 only (AVX2 or AVX-512); on AArch64 the load is refused. "text part only" marks Qwen3-VL-Embedding (`qwen3_vl`): its text tower is served, with last token pooling, not its images; the Herbert README says it is read by the code, not run for this release.
- **measured**: the model ran in our own benchmarks for the article series: Qwen3-Embedding-0.6B, EmbeddingGemma 2, LFM2.5-Embedding-350M and LFM2.5-ColBERT-350M. All four are now in the public code. See [Tests](#tests).
- **no**: the architecture isn't in the public code for this role. **unknown**: no `model_type` in the survey data.

Checked on 6 December 2026 in the public repository [herbert-jit-q4](https://github.com/xigh/herbert-jit-q4), branch [`multi-modeles`](https://github.com/xigh/herbert-jit-q4/tree/multi-modeles) at commit `86410a8` of 3 December 2026 (`src/engine/xlmr.rs`, `src/engine/embed_gemma.rs`, `src/engine/lfm2enc.rs`, `herbert-serve/src/qwen3.rs`, `herbert-serve/src/colbert.rs`). The branch `main` is still the release 0.1.0, commit `64024f2` of 15 November 2026, without the LFM2.5 models nor Qwen3-VL-Embedding. The Herbert README says the LFM2.5 encoder was compiled for x86-64 from this branch, not run there; the builds we measured are listed in [`benchmarks/`](benchmarks/README.md#machines). Only herbert-jit-q4 was searched for embedding and reranker architectures: the configuration code of herbert-rs and of the Qwen3.5 repositories knows chat architectures, and the four `*-bench` repositories hold benchmarks without a model loader. Recognized means the loader accepts the architecture, not that this particular model was validated. EmbeddingGemma 300M (`gemma3_text`), LFM2-ColBERT-350M (the earlier `Lfm2Model` packaging), ModernBERT and BERT aren't in the public code.

## Known gaps

- The survey is a snapshot of 23 November 2026. A model published later isn't here.
- The survey covers the complete model list of 52 publishers, plus the first 1,000 models by downloads and by trending score for each pipeline tag. A model from another publisher outside these lists is missing.
- A repository without safetensors (GGUF or ONNX only, for example) doesn't appear.

## How the survey was made

The public Hugging Face API was queried on 23 November 2026, in two passes:

- the first 1,000 models by downloads, then by trending score, for the pipeline tags `text-generation`, `image-text-to-text`, `feature-extraction`, `sentence-similarity` and `text-ranking` (files `data/hf-2026-11-23/raw-*.json`);
- the complete model list of 52 publishers (Qwen, Google, Meta, Hugging Face, LiquidAI, IBM, Microsoft, Allen AI, Mistral, NVIDIA, BAAI, Jina and others; files `data/hf-2026-11-23/org-*.json`).

The same survey feeds the chat model, embedding and reranker catalogs. The script that ran these queries isn't included; the files are the API responses. An id found in several files is merged: one copy often carries `config` when another doesn't.

## Filters of the HTML page

- Main publishers only (on by default): hides the fine-tunes and copies from other accounts.
- Without quantized versions (on by default): hides GGUF, AWQ, GPTQ, FP8, MLX, ONNX and similar repositories, by name or by the `base_model:quantized:` tag.
- Recognized by Herbert, measured in our benchmarks, mixture of experts only.
- Open source only: licenses approved by the OSI, public domain, and open licenses without use restrictions (CC BY, CC BY-SA, OpenMDW, CDLA permissive, ODC-BY). Excluded: NC and ND licenses, RAIL and OpenRAIL, the Llama, Gemma and LFM licenses, and missing or unknown licenses. This is the license declared on Hugging Face, not a legal reading.
- Effective or active size (the total when the active size is unknown), and free text search.

Test and placeholder repositories (names with "test", "random", "dummy", "debug") are marked as "other" and left out of `CATALOG.md`.

## Regenerating

```sh
sh tools/regenerate.sh
```

This runs `MODE=embedding python3 tools/gen.py`, which rebuilds `CATALOG.md`, `catalog/*.md` and `docs/index.html` from `data/`, offline, with Python 3 and its standard library only. The same generator, with another `MODE`, builds the chat model and reranker catalogs. The page template is `tools/template.html`. The files in `data/hf-2026-11-23/` are trimmed copies of the API responses: only the entries kept by the `feature-extraction` and `sentence-similarity` pipeline tags and with a safetensors parameter count remain, since the generator drops every other entry (`tools/trim_data.py` did the trimming). All 52 `org-*.json` files are kept, even when empty, because the generator counts them.

## Tests

The tests go with the article series "RAG sur petites machines" (RAG on small machines) on [philippe-anel.fr](https://philippe-anel.fr) and with [Herbert](https://github.com/xigh/herbert-jit-q4). Code, raw results and the full method: [`benchmarks/`](benchmarks/).

### What was tested

A retrieval bench: how often the document search of a RAG puts the right passage first, in the first 3, 6 or 10, on two public French question sets, and what it costs in time and memory. Three embedding models, each paired with a reranker: Qwen3-Embedding-0.6B, LFM2.5-Embedding-350M (Liquid AI) and EmbeddingGemma 2 (Google). Four machines: a MacBook with an Apple M1 and 8 GB (Metal), and three PCs on the CPU only, an AMD Ryzen 7 5700G, an AMD Ryzen 5 5500GT with 16 GB and an Intel Core Ultra 7 258V with 32 GB, all with AVX2 and without AVX-512, running the JIT CPU version of Herbert in Q4. The rerankers have their own repository: [small-reranker-models](https://github.com/xigh/small-reranker-models).

### Why

To choose the search models of a RAG that runs on a machine with 8 GB of RAM and no graphics card. The embedding model works at indexing time, over every passage, and at query time, over every question, while it shares memory with the chat model, the reranker and the index. A small public bench answers three questions: does the embedding find more than the words alone, how much time does it cost per question and per indexed document, and how much memory does it take.

### How

The bench calls the real search code of mAIstrow (`doc_index::update` then `doc_index::search`), on two public sets: Syntec (MTEB-French, 90 articles of a collective agreement, 100 questions, easy) and BSARD (Belgian law, a subset of 2,561 articles cut into 3,656 passages, 222 questions from citizens, hard). Each question runs in three modes: words only (BM25), words and meaning (BM25 and the embedding, merged by reciprocal rank fusion), and fine sorting (a reranker sorts the first 24 candidates again). Metrics: R@1, R@3, R@6, R@10, MRR@30, milliseconds per question, and the indexing time. All models in Q4, search depth 30, one run per configuration, on 24 November 2026.

### Results

R@1 / R@6 in %, mode `dense` (words and meaning), with the indexing time of BSARD (3,656 passages):

| Embedding model | Syntec, Mac M1 | Syntec, CPU | BSARD, Mac M1 | BSARD, CPU | BSARD indexing, Mac M1 / Ryzen 5 5500GT / Core Ultra 7 258V |
|---|---|---|---|---|---|
| BM25 only, for reference | 57 / 82 | 57 / 82 | 23 / 49 | 23 / 49 | none |
| Qwen3-Embedding-0.6B | 64 / 90 | 66 / 90 | 35 / 62 | 32 / 61 | 445.9 s / 698.2 s / 1,266.0 s |
| LFM2.5-Embedding-350M | 64 / 88 | 65 / 87 | 32 / 60 | 33 / 59 | 311.6 s / 425.1 s / 685.7 s |
| EmbeddingGemma 2 | 65 / 88 | 64 / 89 | 31 / 59 | 31 / 56 | 205.3 s / 284.9 s / 462.5 s |

The three PCs give the same ranks. The embedding adds 7 to 9 points in first place on Syntec and 8 to 12 on BSARD, for 20 to 364 ms per question in the `dense` mode, BM25 included. Private memory of the server on the CPU: 1,237 to 1,253 MB for Qwen3-Embedding-0.6B, 304 to 316 MB for LFM2.5-Embedding-350M, 283 to 297 MB for EmbeddingGemma 2. With its reranker, EmbeddingGemma 2 with bge-reranker-v2-m3 is clearly ahead on BSARD: 40 % in first place on the Mac (39 % on the CPU), compared to 30 to 32 % for the four Liquid AI and Qwen3 pairs.

### Limits

- On Syntec, one point is one question; on BSARD, about two. The gaps between the three embedding models are in that noise: no winner between Liquid AI and Qwen3.
- Syntec is easy (BM25 alone finds 57 % in first place), BSARD is hard (23 %). The BSARD subset does not compare with published scores on the full corpus.
- Times are measured by the client, on the measured machine, and include BM25; on the Ryzen 7 5700G they went through an ssh tunnel and are not given, except one local counter-run. Metal and the CPU differ by 0 to 3 points.
- The engine builds measured are development builds, identified by their SHA-256 in [`benchmarks/`](benchmarks/). The public code (herbert-jit-q4, branch `multi-modeles`, `86410a8`) now serves the three embedding models on the CPU, LFM2.5-Embedding on x86-64 only: see [`benchmarks/`](benchmarks/) to run the bench again.

## Benchmarks

The benchmarks run on these models, with their code, results and method, are in [`benchmarks/`](benchmarks/).
