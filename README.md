# Tender Starter (learning version)

Files:
- TenderRegistry.sol: smart contract for publishing tenders, submitting bid hashes, and awarding.
- index.html: open in a browser to compute a file's SHA-256 and check it against a recorded hash.

Try it:
1. Open index.html, pick a file, copy its SHA-256.
2. In Remix, deploy TenderRegistry.sol on a test network (e.g. Remix VM).
3. Call publishTender(title, deadline, docHash), then submitBid(id, bidHash), then verifyBid(id, index, fileHash).

Notes:
- This is a starter. It is not tested on a live network, has no bid encryption, and has no login.
- Your team should read it, change it, and be able to explain every line before submitting.
