// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract DonationLedger {
    enum TransactionType { POOL_DEPOSIT, EMERGENCY_DONATION, POOL_ALLOCATION }

    struct Transaction {
        string txId;
        TransactionType txType;
        string donorName;
        string hospitalName;
        string emergencyId;
        string emergencyTitle;
        uint256 amount;
        uint256 timestamp;
        string approvedBy; // For Pool Allocation
    }

    Transaction[] public transactions;
    mapping(string => bool) public recordedTxs;

    event TransactionRecorded(
        string indexed txId,
        TransactionType indexed txType,
        string donorName,
        string emergencyId,
        uint256 amount,
        uint256 timestamp
    );

    function recordPoolDeposit(
        string memory _txId,
        string memory _donorName,
        uint256 _amount
    ) public {
        require(!recordedTxs[_txId], "Transaction already recorded");

        Transaction memory newTx = Transaction({
            txId: _txId,
            txType: TransactionType.POOL_DEPOSIT,
            donorName: _donorName,
            hospitalName: "MedAid Pool",
            emergencyId: "POOL",
            emergencyTitle: "Global Emergency Pool",
            amount: _amount,
            timestamp: block.timestamp,
            approvedBy: ""
        });

        transactions.push(newTx);
        recordedTxs[_txId] = true;

        emit TransactionRecorded(_txId, TransactionType.POOL_DEPOSIT, _donorName, "POOL", _amount, block.timestamp);
    }

    function recordEmergencyDonation(
        string memory _txId,
        string memory _donorName,
        string memory _hospitalName,
        string memory _emergencyId,
        string memory _emergencyTitle,
        uint256 _amount
    ) public {
        require(!recordedTxs[_txId], "Transaction already recorded");

        Transaction memory newTx = Transaction({
            txId: _txId,
            txType: TransactionType.EMERGENCY_DONATION,
            donorName: _donorName,
            hospitalName: _hospitalName,
            emergencyId: _emergencyId,
            emergencyTitle: _emergencyTitle,
            amount: _amount,
            timestamp: block.timestamp,
            approvedBy: ""
        });

        transactions.push(newTx);
        recordedTxs[_txId] = true;

        emit TransactionRecorded(_txId, TransactionType.EMERGENCY_DONATION, _donorName, _emergencyId, _amount, block.timestamp);
    }

    function recordPoolAllocation(
        string memory _txId,
        string memory _hospitalName,
        string memory _emergencyId,
        string memory _emergencyTitle,
        uint256 _amount,
        string memory _approvedBy
    ) public {
        require(!recordedTxs[_txId], "Transaction already recorded");

        Transaction memory newTx = Transaction({
            txId: _txId,
            txType: TransactionType.POOL_ALLOCATION,
            donorName: "Medical Emergency Pool",
            hospitalName: _hospitalName,
            emergencyId: _emergencyId,
            emergencyTitle: _emergencyTitle,
            amount: _amount,
            timestamp: block.timestamp,
            approvedBy: _approvedBy
        });

        transactions.push(newTx);
        recordedTxs[_txId] = true;

        emit TransactionRecorded(_txId, TransactionType.POOL_ALLOCATION, "POOL", _emergencyId, _amount, block.timestamp);
    }

    function getTransactionCount() public view returns (uint256) {
        return transactions.length;
    }
}
