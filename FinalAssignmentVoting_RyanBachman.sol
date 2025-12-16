// Ryan Bachman
// University of Advancing Technology
// Fall 2025, Grad 2
// Final Assignment - Funny Secure Voting for Major Potato Chip Brands!

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/*
    Chip Brand Voting (Secure Voting DApp)
    - Votes for top 5 potato chip brands
    - One vote per address
    - Governance: owner controls election lifecycle (start/end) and optional allowlist
    - Demonstrates blockchain ledger concepts: signed transactions (implicit), hashing, events (audit trail)
*/

contract ChipBrandVoting {
    // Governance / Admin
    address public owner;                 // Governance owner (deployer)
    bool public electionActive;           // Is voting open?

    // Optional: allowlist governance (if enabled, only approved voters can vote)
    bool public allowlistEnabled;
    mapping(address => bool) public allowlisted;

    // Voting Data
    // Fixed top 5 brands for the project (you can change names if you want)
    string[5] public brands = [
        "Lay's",
        "Pringles",
        "Doritos",
        "Ruffles",
        "Kettle Brand"
    ];

    // One vote per address
    mapping(address => bool) public hasVoted;

    // Vote counts per brand index (0..4)
    uint256[5] public voteCounts;

    // Total votes (simple metric for demo)
    uint256 public totalVotes;

    // Events (public audit trail)
    event ElectionStarted(uint256 timestamp);
    event ElectionEnded(uint256 timestamp, uint8 winnerIndex, uint256 winnerVotes);
    event VoterAllowlisted(address voter, bool allowed);
    event VoteCast(address indexed voter, uint8 indexed brandIndex, uint256 timestamp);

    // Constructor
    constructor() {
        owner = msg.sender;        // Governance: deployer is owner
        electionActive = true;     // Start election immediately for easy demo
        emit ElectionStarted(block.timestamp);
    }

    // Modifiers (access control)
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this");
        _;
    }

    modifier whenActive() {
        require(electionActive, "Election is not active");
        _;
    }

    // Governance Functions
    function setAllowlistEnabled(bool enabled) external onlyOwner {
        allowlistEnabled = enabled;
    }

    function setAllowlisted(address voter, bool allowed) external onlyOwner {
        allowlisted[voter] = allowed;
        emit VoterAllowlisted(voter, allowed);
    }

    function startElection() external onlyOwner {
        require(!electionActive, "Election already active");
        electionActive = true;
        emit ElectionStarted(block.timestamp);
    }

    function endElection() external onlyOwner whenActive {
        electionActive = false;

        (uint8 winnerIndex, uint256 winnerVotes) = getWinner();
        emit ElectionEnded(block.timestamp, winnerIndex, winnerVotes);
    }

    // Voting Function (the core DApp)
    function vote(uint8 brandIndex) external whenActive {
        require(brandIndex < 5, "Invalid brand index (0-4)");
        require(!hasVoted[msg.sender], "Address already voted");

        // Optional governance control
        if (allowlistEnabled) {
            require(allowlisted[msg.sender], "Not allowlisted to vote");
        }

        // Record vote (state update is immutable once mined into chain history)
        hasVoted[msg.sender] = true;
        voteCounts[brandIndex] += 1;
        totalVotes += 1;

        emit VoteCast(msg.sender, brandIndex, block.timestamp);
    }

    // Read Functions (results)
    function getBrand(uint8 brandIndex) external view returns (string memory) {
        require(brandIndex < 5, "Invalid brand index (0-4)");
        return brands[brandIndex];
    }

    function getAllVoteCounts() external view returns (uint256[5] memory) {
        return voteCounts;
    }

    function getWinner() public view returns (uint8 winnerIndex, uint256 winnerVotes) {
        uint8 bestIndex = 0;
        uint256 bestVotes = voteCounts[0];

        for (uint8 i = 1; i < 5; i++) {
            if (voteCounts[i] > bestVotes) {
                bestVotes = voteCounts[i];
                bestIndex = i;
            }
        }
        return (bestIndex, bestVotes);
    }

    // Hashing Demo (shows hashing algorithm usage)
    function voteReceiptHash(address voter) external view returns (bytes32) {
        // This is NOT a signature; it's a hash that can act as a receipt identifier.
        // It demonstrates cryptographic hashing (keccak256) for integrity/audit use.
        return keccak256(abi.encodePacked(address(this), voter, hasVoted[voter]));
    }
}
