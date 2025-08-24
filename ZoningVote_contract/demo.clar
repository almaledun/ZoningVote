;; ZoningVote Contract Demo Script
;; This script demonstrates the basic usage of the ZoningVote contract

;; First, let's check the initial state
(print "=== Initial Contract State ===")
(print "Contract admin:")
(contract-call? .ZoningVote get-contract-admin)

(print "Proposal counter:")
(contract-call? .ZoningVote get-proposal-counter)

(print "Is deployer authorized:")
(contract-call? .ZoningVote is-authorized-voter 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Add another authorized voter
(print "\n=== Adding Authorized Voter ===")
(contract-call? .ZoningVote add-authorized-voter 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)

(print "Is new user authorized:")
(contract-call? .ZoningVote is-authorized-voter 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)

;; Create a zoning proposal
(print "\n=== Creating Zoning Proposal ===")
(contract-call? .ZoningVote create-proposal 
    "Rezone Main Street" 
    "Change zoning from residential to mixed-use for Main Street between 1st and 5th Avenue"
    u1000) ;; Voting duration of 1000 blocks

(print "Proposal counter after creation:")
(contract-call? .ZoningVote get-proposal-counter)

(print "Proposal details:")
(contract-call? .ZoningVote get-proposal u1)

;; Cast some votes (would need to switch tx-sender in real usage)
(print "\n=== Voting Results ===")
(print "Proposal results:")
(contract-call? .ZoningVote get-proposal-results u1)