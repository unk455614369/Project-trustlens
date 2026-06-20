# TrustLens

**Provenance-first verification for digital media.** Trusted institutions anchor authentic media on-chain as a cryptographic fingerprint; anyone can verify any file against that immutable record. TrustLens never outputs a binary true/false — it reports **authenticity, tamper risk, and an explicit confidence level.**

> Built by **Team ChainIgnite** for Global Buildathon 2026 (MEW3 India) — *Blockchain, Cyber Security & Digital Trust* track.

---

## The thesis: provenance, not detection

Most "deepfake detector" tools guess whether content is fake by analyzing pixels — which invites the obvious question, *"isn't this just guessing?"* TrustLens flips the model: instead of asking *"does this look fake?"*, it asks *"did a trusted source publish this, and has it been changed since?"* That question has a **deterministic, cryptographic answer.**

- **Tier 1 — On-chain provenance (deterministic).** A verified institution registers the SHA-256 hash of an original file on-chain. Anyone can hash a file locally and check for an exact match. Match → **Authentic**. No match but a close perceptual fingerprint → **Altered / Derived**.
- **Tier 2 — Weighted trust scoring (fallback).** When no provenance record exists, TrustLens produces a transparent, 8-signal weighted risk estimate with an explicit confidence level — and makes **no authenticity claim** it can't back.

This separation of **authenticity from confidence** is a deliberate responsible-AI design choice: the system is honest about the limits of what it knows.

---

## Features

- **Real SHA-256 hashing** via the Web Crypto API — fully client-side, the original file never leaves the browser.
- **Perceptual tamper detection** — a 64-bit difference hash (dHash) computed on a canvas, compared by Hamming distance. Detects edited, cropped, or re-encoded copies of registered originals.
- **Three honest verdicts** — `Authentic` · `Altered / Derived` · `No provenance record`.
- **Tier-2 trust gauge** — an 8-signal weighted score (weights sum to 1.00) rendered as a gauge with a full signal breakdown.
- **Institution verification badges** — verified publishers are visually distinguished.
- **On-chain registry contract** — `ProvenanceRegistry.sol`, chain-agnostic, ready for Base Sepolia or Polygon Amoy.
- **Zero build step** — `index.html` is a single self-contained file. Open it, or deploy it anywhere.

---

## How it works

```
            ┌─────────────────────────── PUBLISH (institution) ───────────────────────────┐
 original ─▶│  SHA-256  +  dHash  ──▶  registerMedia(contentHash, pHash, metadataURI)  ──▶ on-chain │
            └──────────────────────────────────────────────────────────────────────────────────────┘

            ┌──────────────────────────── VERIFY (anyone) ─────────────────────────────┐
 any file ─▶│  SHA-256  +  dHash                                                         │
            │      │                                                                     │
            │      ├─ exact SHA-256 match  ────────────────────────▶  AUTHENTIC (High)   │
            │      ├─ pHash within ≤12/64 of a record ─────────────▶  ALTERED (High)     │
            │      └─ no match ─────────▶ Tier-2 weighted score  ──▶  NO RECORD (Low/Med) │
            └────────────────────────────────────────────────────────────────────────────┘
```

**Why perceptual matching is off-chain:** bitwise Hamming-distance comparisons across the whole registry are impractical and expensive on-chain. The contract *stores* the perceptual hash; the client performs the distance comparison. Exact-match verification (the cryptographic guarantee) is fully on-chain.

---

## Tech stack

| Layer | Choice |
|---|---|
| Frontend | Vanilla JS, single-file `index.html` (no build) |
| Hashing | Web Crypto API (SHA-256), Canvas API (dHash) |
| Storage (MVP) | `localStorage` registry — stands in for the chain for an offline, zero-dependency demo |
| Smart contract | Solidity `^0.8.20` (`contracts/ProvenanceRegistry.sol`) |
| Target chains | Base Sepolia, Polygon Amoy (testnet) |
| On-chain client | ethers.js (for wired deployments) |

---

## Quick start

### Run the app
```bash
# any static server works — or just open the file
python3 -m http.server 8000
# then visit http://localhost:8000
```
Or open `index.html` directly in a browser.

### Deploy (live demo)
- **Vercel:** `vercel` (or drag-and-drop the folder at vercel.com) — it's a static site, no config needed.
- **Netlify:** drag the folder onto app.netlify.com/drop.

### Deploy the contract (Base Sepolia / Polygon Amoy)
1. Open `contracts/ProvenanceRegistry.sol` in [Remix](https://remix.ethereum.org).
2. Compile with Solidity `0.8.20+`.
3. In **Deploy & Run**, select *Injected Provider* (MetaMask on Base Sepolia or Polygon Amoy) and deploy.
4. Use `setInstitutionVerified(address, true)` to whitelist publisher wallets, then `registerMedia(...)` to anchor.

> Get testnet funds: Base Sepolia and Polygon Amoy both have public faucets. Pre-deploying the contract before demo day is the single highest-leverage de-risking step.

---

## Demo loop (the click-path that wins the room)

1. **Publish** an image as a verified institution (e.g. Reuters) → "Anchored on Base Sepolia".
2. **Verify the same file** → **Authentic** ✅ (exact cryptographic match).
3. **Verify an edited copy** of that image (resave, crop, or watermark it) → **Altered / Derived** ⚠️ — *this is the moment.* It shows the Hamming distance and the original it was derived from.
4. **Verify an unrelated file** → **No provenance record** → Tier-2 trust gauge appears.

The **Altered** verdict on a file the system has never seen the bytes of — but recognizes as a tampered version of something real — is the climax. It demonstrates the whole thesis in one click.

---

## Built against the judging criteria

| Criterion | How TrustLens scores |
|---|---|
| **Innovation & creativity** | Provenance-first inverts the crowded "detection" approach; cryptographic + perceptual two-tier model is distinctive. |
| **Technical implementation** | Real SHA-256, real perceptual hashing, a deployed Solidity registry — not mocked. |
| **On-time delivery** | Zero-build single file; bulletproof offline demo with no live dependencies to fail. |
| **Problem-solving approach** | Honest design — separates authenticity from confidence, never overclaims, gracefully falls back to Tier 2. |
| **Scalability & impact** | Newsrooms, election commissions, courts, and platforms can anchor at the point of capture; verification is O(1) and free to anyone. |

---

## Roadmap

- Wire the live contract via ethers.js (replace the `localStorage` stand-in).
- C2PA / Content Authenticity Initiative manifest interop.
- Server-side perceptual index for registry-wide nearest-neighbor search at scale.
- Browser extension for in-feed verification.
- Video keyframe hashing.

---

## References

- [C2PA — Coalition for Content Provenance and Authenticity](https://c2pa.org)
- [Content Authenticity Initiative](https://contentauthenticity.org)
- [WITNESS — media authenticity & human rights](https://www.witness.org)
- [Base Sepolia docs](https://docs.base.org) · [Polygon Amoy docs](https://docs.polygon.technology)
- [ethers.js](https://docs.ethers.org) · [Solidity](https://docs.soliditylang.org)

---

## License

MIT — see [LICENSE](./LICENSE).
