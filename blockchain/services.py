import json
import os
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
        
        # Load ABI from a pre-compiled file or defined here
        # For simplicity in this step, we'll define the expected ABI
        self.abi = [
            {
                "anonymous": False,
                "inputs": [
                    {"indexed": True, "internalType": "string", "name": "donationId", "type": "string"},
                    {"indexed": False, "internalType": "string", "name": "donorName", "type": "string"},
                    {"indexed": False, "internalType": "uint256", "name": "amount", "type": "uint256"}
                ],
                "name": "DonationRecorded",
                "type": "event"
            },
            {
                "inputs": [
                    {"internalType": "string", "name": "_donationId", "type": "string"},
                    {"internalType": "string", "name": "_donorName", "type": "string"},
                    {"internalType": "string", "name": "_emergencyTitle", "type": "string"},
                    {"internalType": "uint256", "name": "_amount", "type": "uint256"}
                ],
                "name": "recordDonation",
                "outputs": [],
                "stateMutability": "nonpayable",
                "type": "function"
            }
        ]

    def is_connected(self):
        return self.w3.is_connected()

    def record_donation_on_blockchain(self, donation_id, donor_name, emergency_title, amount):
        print("--------------------------------------------------")
        print(f"BLOCKCHAIN DEBUG: Recording Donation {donation_id}")
        print(f"RPC URL: {self.rpc_url}")
        print(f"Admin Account: {self.account}")
        print(f"Contract Address: {self.contract_address}")
        
        if not self.is_connected():
            print("ERROR: Blockchain not connected. Is Ganache running?")
            return f"offline_hash_{donation_id}"

        if not self.contract_address or not self.private_key or not self.account:
            print("ERROR: Blockchain configuration missing in .env")
            print(f"Check: Account={self.account}, Contract={self.contract_address}, Key={'Set' if self.private_key else 'Missing'}")
            return f"simulated_hash_{donation_id}"

        try:
            contract = self.w3.eth.contract(address=self.contract_address, abi=self.abi)
            
            # Ensure amount is a clean integer
            amount_wei = int(float(amount)) 

            nonce = self.w3.eth.get_transaction_count(self.account)
            
            transaction = contract.functions.recordDonation(
                str(donation_id),
                donor_name,
                emergency_title,
                amount_wei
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
            print(f"SUCCESS: Transaction Hash: {hex_hash}")
            print("--------------------------------------------------")
            return hex_hash

        except Exception as e:
            print(f"BLOCKCHAIN CRITICAL ERROR: {str(e)}")
            import traceback
            traceback.print_exc()
            print("--------------------------------------------------")
            return f"error_hash_{donation_id}"
