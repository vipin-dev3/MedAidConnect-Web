import json
import os
import time
from web3 import Web3
from django.conf import settings
from decimal import Decimal

class BlockchainService:
    def __init__(self):
        # Ganache default RPC URL
        self.rpc_url = getattr(settings, 'BLOCKCHAIN_RPC_URL', 'http://127.0.0.1:7545')
        self.w3 = Web3(Web3.HTTPProvider(self.rpc_url))
        
        self.account = getattr(settings, 'BLOCKCHAIN_ADMIN_ACCOUNT', None)
        self.private_key = getattr(settings, 'BLOCKCHAIN_PRIVATE_KEY', None)
        self.contract_address = getattr(settings, 'BLOCKCHAIN_CONTRACT_ADDRESS', None)
        
        # Updated ABI to include hospital and timestamp per Phase 15 requirements
        self.abi = [
            {
                "anonymous": False,
                "inputs": [
                    {"indexed": True, "internalType": "string", "name": "donationId", "type": "string"},
                    {"indexed": False, "internalType": "string", "name": "donorName", "type": "string"},
                    {"indexed": False, "internalType": "string", "name": "hospitalName", "type": "string"},
                    {"indexed": False, "internalType": "uint256", "name": "amount", "type": "uint256"},
                    {"indexed": False, "internalType": "uint256", "name": "timestamp", "type": "uint256"},
                    {"indexed": True, "internalType": "string", "name": "emergencyId", "type": "string"}
                ],
                "name": "DonationRecorded",
                "type": "event"
            },
            {
                "anonymous": False,
                "inputs": [
                    {"indexed": True, "internalType": "string", "name": "emergencyId", "type": "string"},
                    {"indexed": False, "internalType": "string", "name": "hospitalName", "type": "string"},
                    {"indexed": False, "internalType": "uint256", "name": "amount", "type": "uint256"},
                    {"indexed": False, "internalType": "uint256", "name": "timestamp", "type": "uint256"}
                ],
                "name": "FundsDisbursed",
                "type": "event"
            },
            {
                "inputs": [
                    {"internalType": "string", "name": "_donationId", "type": "string"},
                    {"internalType": "string", "name": "_donorName", "type": "string"},
                    {"internalType": "string", "name": "_hospitalName", "type": "string"},
                    {"internalType": "uint256", "name": "_amount", "type": "uint256"},
                    {"internalType": "string", "name": "_emergencyId", "type": "string"}
                ],
                "name": "recordDonation",
                "outputs": [],
                "stateMutability": "nonpayable",
                "type": "function"
            },
            {
                "inputs": [
                    {"internalType": "string", "name": "_emergencyId", "type": "string"},
                    {"internalType": "string", "name": "_hospitalName", "type": "string"},
                    {"internalType": "uint256", "name": "_amount", "type": "uint256"}
                ],
                "name": "recordDisbursement",
                "outputs": [],
                "stateMutability": "nonpayable",
                "type": "function"
            }
        ]

    def is_connected(self):
        return self.w3.is_connected()

    def get_blockchain_logs(self):
        """Fetches the latest donation events directly from the smart contract."""
        if not self.is_connected() or not self.contract_address:
            return []
        try:
            contract = self.w3.eth.contract(address=self.contract_address, abi=self.abi)
            # Fetch logs from the smart contract events
            events = contract.events.DonationRecorded.get_logs(from_block=0)
            logs = []
            for event in reversed(events):
                logs.append({
                    "donation_id": event.args.donationId,
                    "donor": event.args.donorName,
                    "hospital": event.args.hospitalName,
                    "amount": event.args.amount,
                    "timestamp": event.args.timestamp,
                    "emergency_id": event.args.emergencyId,
                    "tx_hash": self.w3.to_hex(event.transactionHash),
                })
            return logs[:20]
        except Exception as e:
            print(f"BLOCKCHAIN LOG ERROR: {e}")
            return []

    def record_disbursement_on_blockchain(self, emergency_id, hospital_name, amount):
        print("--------------------------------------------------")
        print(f"BLOCKCHAIN: Recording Immutable Disbursement for Case {emergency_id}")
        
        if not self.is_connected():
            return f"offline_disburse_{emergency_id}"

        if not self.contract_address or not self.private_key:
            return f"simulated_disburse_{emergency_id}"

        try:
            contract = self.w3.eth.contract(address=self.contract_address, abi=self.abi)
            amount_val = int(float(amount)) 

            nonce = self.w3.eth.get_transaction_count(self.account)
            
            transaction = contract.functions.recordDisbursement(
                str(emergency_id),
                hospital_name,
                amount_val
            ).build_transaction({
                'chainId': self.w3.eth.chain_id,
                'gas': 1000000,
                'gasPrice': self.w3.eth.gas_price,
                'nonce': nonce,
                'from': self.account,
            })

            signed_txn = self.w3.eth.account.sign_transaction(transaction, private_key=self.private_key)
            tx_hash = self.w3.eth.send_raw_transaction(signed_txn.raw_transaction)
            
            hex_hash = self.w3.to_hex(tx_hash)
            print(f"BLOCKCHAIN DISBURSE SUCCESS: Hash {hex_hash}")
            print("--------------------------------------------------")
            return hex_hash

        except Exception as e:
            print(f"BLOCKCHAIN DISBURSE ERROR: {str(e)}")
            return f"error_disburse_{emergency_id}"

    def record_donation_on_blockchain(self, donation_id, donor_name, hospital_name, amount, emergency_id):
        print("--------------------------------------------------")
        print(f"BLOCKCHAIN: Recording Immutable Transaction for ID {donation_id}")
        
        if not self.is_connected():
            print("ERROR: Ganache not connected.")
            return f"offline_hash_{donation_id}"

        if not self.contract_address or not self.private_key:
            return f"simulated_hash_{donation_id}"

        try:
            contract = self.w3.eth.contract(address=self.contract_address, abi=self.abi)
            
            # Ensure amount is a clean integer for the contract
            amount_val = int(float(amount)) 

            nonce = self.w3.eth.get_transaction_count(self.account)
            
            transaction = contract.functions.recordDonation(
                str(donation_id),
                donor_name,
                hospital_name,
                amount_val,
                str(emergency_id)
            ).build_transaction({
                'chainId': self.w3.eth.chain_id,
                'gas': 1000000,
                'gasPrice': self.w3.eth.gas_price,
                'nonce': nonce,
                'from': self.account,
            })

            signed_txn = self.w3.eth.account.sign_transaction(transaction, private_key=self.private_key)
            tx_hash = self.w3.eth.send_raw_transaction(signed_txn.raw_transaction)
            
            hex_hash = self.w3.to_hex(tx_hash)
            print(f"BLOCKCHAIN SUCCESS: Hash {hex_hash}")
            print("--------------------------------------------------")
            return hex_hash

        except Exception as e:
            print(f"BLOCKCHAIN ERROR: {str(e)}")
            return f"error_hash_{donation_id}"
