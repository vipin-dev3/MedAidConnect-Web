// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract DonationLedger {
    struct Donation {
        string donationId;
        string donorName;
        string hospitalName;
        uint256 amount;
        uint256 timestamp;
        string emergencyId;
    }

    struct Disbursement {
        string emergencyId;
        string hospitalName;
        uint256 amount;
        uint256 timestamp;
    }

    mapping(string => Donation) public donations;
    string[] public donationIds;

    Disbursement[] public disbursements;

    event DonationRecorded(
        string indexed donationId,
        string donorName,
        string hospitalName,
        uint256 amount,
        uint256 timestamp,
        string indexed emergencyId
    );

    event FundsDisbursed(
        string indexed emergencyId,
        string hospitalName,
        uint256 amount,
        uint256 timestamp
    );

    function recordDonation(
        string memory _donationId,
        string memory _donorName,
        string memory _hospitalName,
        uint256 _amount,
        string memory _emergencyId
    ) public {
        require(bytes(donations[_donationId].donationId).length == 0, "Donation already recorded");

        Donation memory newDonation = Donation({
            donationId: _donationId,
            donorName: _donorName,
            hospitalName: _hospitalName,
            amount: _amount,
            timestamp: block.timestamp,
            emergencyId: _emergencyId
        });

        donations[_donationId] = newDonation;
        donationIds.push(_donationId);

        emit DonationRecorded(
            _donationId,
            _donorName,
            _hospitalName,
            _amount,
            block.timestamp,
            _emergencyId
        );
    }

    function recordDisbursement(
        string memory _emergencyId,
        string memory _hospitalName,
        uint256 _amount
    ) public {
        Disbursement memory newDisbursement = Disbursement({
            emergencyId: _emergencyId,
            hospitalName: _hospitalName,
            amount: _amount,
            timestamp: block.timestamp
        });

        disbursements.push(newDisbursement);

        emit FundsDisbursed(
            _emergencyId,
            _hospitalName,
            _amount,
            block.timestamp
        );
    }

    function getDonationCount() public view returns (uint256) {
        return donationIds.length;
    }

    function getDisbursementCount() public view returns (uint256) {
        return disbursements.length;
    }
}
