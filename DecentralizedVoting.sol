// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract DecentralizedVoting {

    //  Owner (Election Commission)
    address public owner;

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    //  Candidate structure
    struct Candidate {
        string name;
        uint256 voteCount;
    }

    Candidate[] public candidates;

    //  Voter tracking
    mapping(address => bool) public registeredVoters;
    mapping(address => bool) public hasVoted;

    bool public votingEnded;

    //  Events
    event CandidateAdded(string name);
    event VoterRegistered(address voter);
    event Voted(address voter, uint candidateId);
    event VotingEnded();

    //  Register voter
    function registerVoter(address _voter) public onlyOwner {
        require(!registeredVoters[_voter], "Already registered");
        registeredVoters[_voter] = true;
        emit VoterRegistered(_voter);
    }

    //  Add candidate
    function addCandidate(string memory _name) public onlyOwner {
        require(!votingEnded, "Voting already ended");
        candidates.push(Candidate(_name, 0));
        emit CandidateAdded(_name);
    }

    //  Vote
    function vote(uint256 _candidateId) public {
        require(registeredVoters[msg.sender], "Not registered");
        require(!hasVoted[msg.sender], "Already voted");
        require(!votingEnded, "Voting ended");
        require(_candidateId < candidates.length, "Invalid candidate");

        hasVoted[msg.sender] = true;
        candidates[_candidateId].voteCount += 1;

        emit Voted(msg.sender, _candidateId);
    }

    // End voting
    function endVoting() public onlyOwner {
        require(!votingEnded, "Already ended");
        votingEnded = true;
        emit VotingEnded();
    }

    //  Get winner
    function getWinner() public view returns (string memory winnerName) {
        require(votingEnded, "Voting not ended");

        uint maxVotes = 0;
        uint winnerIndex = 0;

        for (uint i = 0; i < candidates.length; i++) {
            if (candidates[i].voteCount > maxVotes) {
                maxVotes = candidates[i].voteCount;
                winnerIndex = i;
            }
        }

        winnerName = candidates[winnerIndex].name;
    }
}
