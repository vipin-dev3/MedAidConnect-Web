// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract DonationLedger {
    struct Donation {
        string donationId;
        string donorName;
        string emergencyTitle;
        uint256 amount;
        uint256 timestamp;
    }

    mapping(string => Donation) public donations;
    string[] public donationIds;

    event DonationRecorded(
        string indexed donationId,
        string donorName,
        uint256 amount
    );

    function recordDonation(
        string memory _donationId,
        string memory _donorName,
        string memory _emergencyTitle,
        uint256 _amount
    ) public {
        require(bytes(donations[_donationId].donationId).length == 0, "Donation already recorded");

        Donation memory newDonation = Donation({
            donationId: _donationId,
            donorName: _donorName,
            emergencyTitle: _emergencyTitle,
            amount: _amount,
            timestamp: block.timestamp
        });

        donations[_donationId] = newDonation;
        donationIds.push(_donationId);

        emit DonationRecorded(_donationId, _donorName, _amount);
    }

    function getDonationCount() public view returns (uint256) {
        return donationIds.length;
    }

    function getDonationDetails(string memory _donationId) public view returns (
        string memory donorName,
        string memory emergencyTitle,
        uint256 amount,
        uint256 timestamp
    ) {
        Donation memory d = donations[_donationId];
        return (d.donorName, d.emergencyTitle, d.amount, d.timestamp);
    }
}
