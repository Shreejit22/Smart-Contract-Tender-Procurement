// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// Starter contract: publish tender, submit bid hash, award contract.
/// Deploy in Remix (https://remix.ethereum.org) on a test network.
contract TenderRegistry {
    struct Tender {
        address authority;
        string title;
        uint256 deadline;   // unix timestamp
        bytes32 docHash;    // SHA-256 of the tender document
        bool awarded;
        address winner;
    }

    struct Bid {
        address bidder;
        bytes32 bidHash;    // SHA-256 of the bid document
        uint256 timestamp;
    }

    uint256 public tenderCount;
    mapping(uint256 => Tender) public tenders;
    mapping(uint256 => Bid[]) private bids;

    event TenderPublished(uint256 indexed id, address authority, bytes32 docHash, uint256 deadline);
    event BidSubmitted(uint256 indexed id, address bidder, bytes32 bidHash, uint256 timestamp);
    event ContractAwarded(uint256 indexed id, address winner);

    function publishTender(string calldata title, uint256 deadline, bytes32 docHash) external returns (uint256) {
        require(deadline > block.timestamp, "Deadline must be in the future");
        tenderCount++;
        tenders[tenderCount] = Tender(msg.sender, title, deadline, docHash, false, address(0));
        emit TenderPublished(tenderCount, msg.sender, docHash, deadline);
        return tenderCount;
    }

    function submitBid(uint256 id, bytes32 bidHash) external {
        Tender storage t = tenders[id];
        require(t.authority != address(0), "Tender does not exist");
        require(block.timestamp < t.deadline, "Bidding is closed");
        bids[id].push(Bid(msg.sender, bidHash, block.timestamp));
        emit BidSubmitted(id, msg.sender, bidHash, block.timestamp);
    }

    function awardContract(uint256 id, address winner) external {
        Tender storage t = tenders[id];
        require(msg.sender == t.authority, "Only the authority can award");
        require(block.timestamp >= t.deadline, "Bidding still open");
        require(!t.awarded, "Already awarded");

        bool found = false;
        for (uint256 i = 0; i < bids[id].length; i++) {
            if (bids[id][i].bidder == winner) { found = true; break; }
        }
        require(found, "Winner has no bid");

        t.awarded = true;
        t.winner = winner;
        emit ContractAwarded(id, winner);
    }

    function bidCount(uint256 id) external view returns (uint256) {
        return bids[id].length;
    }

    function getBid(uint256 id, uint256 index) external view returns (address, bytes32, uint256) {
        Bid storage b = bids[id][index];
        return (b.bidder, b.bidHash, b.timestamp);
    }

    /// Verification: does the hash of a submitted file match the recorded bid hash?
    function verifyBid(uint256 id, uint256 index, bytes32 fileHash) external view returns (bool) {
        return bids[id][index].bidHash == fileHash;
    }
}
