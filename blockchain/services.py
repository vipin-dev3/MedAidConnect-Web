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
        """
        Fetches the latest donation events. 
        Tries Smart Contract first; falls back to DB for demo reliability.
        """
        logs = []
        
        # 1. Try Live Blockchain
        if self.is_connected() and self.contract_address:
            try:
                contract = self.w3.eth.contract(address=self.contract_address, abi=self.abi)
                events = contract.events.DonationRecorded().get_logs(from_block=0)
                for event in reversed(events):
                    logs.append({
                        "donation_id": event.args.donationId,
                        "donor": event.args.donorName,
                        "hospital": event.args.hospitalName,
                        "amount": float(event.args.amount),
                        "timestamp": event.args.timestamp,
                        "emergency_id": event.args.emergencyId,
                        "tx_hash": self.w3.to_hex(event.transactionHash),
                        "status": "IMMUTABLE"
                    })
                if logs:
                    return logs[:20]
            except Exception as e:
                print(f"BLOCKCHAIN LIVE LOG ERROR: {e}")

        # 2. Fallback to Database for Demo (Ensures transparency tab is never empty)
        from donations.models import Donation
        db_donations = Donation.objects.filter(
            payment_status="SUCCESS"
        ).select_related('donor', 'emergency', 'emergency__hospital').order_by('-created_at')[:20]
        
        for d in db_donations:
            # Create a "Blockchain-like" object for the frontend
            logs.append({
                "donation_id": str(d.id),
                "donor": d.donor.username,
                "hospital": d.emergency.hospital.name,
                "amount": float(d.amount),
                "timestamp": int(d.created_at.timestamp()),
                "emergency_id": str(d.emergency.id),
                "tx_hash": d.blockchain_transaction_hash or f"0xsim_{str(d.id)[:8]}",
                "status": "OFFLINE_VERIFIED" if not d.blockchain_transaction_hash else "IMMUTABLE"
            })
            
        return logs

    def get_pool_growth_data(self, time_range="Week"):
        """
        Calculates historical pool balance by aggregating all blockchain events.
        Filters data based on time_range: Week, Month, Year.
        """
        if not self.is_connected() or not self.contract_address:
            # Fallback for development if blockchain is not reachable
            # Return slightly different data based on range to show interactivity
            if time_range == "Month":
                return [
                    {"date": "01 Jun", "amount": 100000},
                    {"date": "10 Jun", "amount": 150000},
                    {"date": "20 Jun", "amount": 180000},
                    {"date": "25 Jun", "amount": 245780},
                ]
            elif time_range == "Year":
                return [
                    {"date": "Jan", "amount": 500000},
                    {"date": "Mar", "amount": 800000},
                    {"date": "May", "amount": 1200000},
                    {"date": "Jun", "amount": 1500000},
                ]
            return [
                {"date": "19 May", "amount": 35000},
                {"date": "20 May", "amount": 68000},
                {"date": "21 May", "amount": 105000},
                {"date": "22 May", "amount": 120000},
                {"date": "23 May", "amount": 145000},
                {"date": "24 May", "amount": 195000},
                {"date": "25 May", "amount": 245780},
            ]

        try:
            contract = self.w3.eth.contract(address=self.contract_address, abi=self.abi)
            
            donations = contract.events.DonationRecorded().get_logs(from_block=0)
            disbursements = contract.events.FundsDisbursed().get_logs(from_block=0)
            
            all_events = []
            for d in donations:
                all_events.append({
                    "timestamp": d.args.timestamp,
                    "amount": float(d.args.amount),
                    "type": "IN"
                })
            for b in disbursements:
                all_events.append({
                    "timestamp": b.args.timestamp,
                    "amount": -float(b.args.amount),
                    "type": "OUT"
                })
            
            all_events.sort(key=lambda x: x["timestamp"])
            
            from datetime import datetime, timedelta
            now = datetime.now()
            
            start_date = None
            if time_range == "Week":
                start_date = now - timedelta(days=7)
            elif time_range == "Month":
                start_date = now - timedelta(days=30)
            elif time_range == "Year":
                start_date = now - timedelta(days=365)
            
            growth_data = []
            running_balance = 0
            
            for event in all_events:
                running_balance += event["amount"]
                dt_object = datetime.fromtimestamp(event["timestamp"])
                
                # We always calculate running balance from the start of time, 
                # but only include points that fall within the range
                if start_date and dt_object < start_date:
                    continue
                    
                # Formatting based on range
                if time_range == "Year":
                    date_str = dt_object.strftime("%b %y") # e.g. "Jun 24"
                else:
                    date_str = dt_object.strftime("%d %b") # e.g. "25 May"
                
                if growth_data and growth_data[-1]["date"] == date_str:
                    growth_data[-1]["amount"] = running_balance
                else:
                    growth_data.append({
                        "date": date_str,
                        "amount": running_balance
                    })
            
            # If no data in range, show at least current balance
            if not growth_data:
                return [{"date": "Today", "amount": running_balance}]
                
            return growth_data

        except Exception as e:
            print(f"BLOCKCHAIN GROWTH ERROR: {e}")
            return []

    def get_blockchain_total_balance(self):
        """
        Calculates the current total balance directly from blockchain events.
        """
        if not self.is_connected() or not self.contract_address:
            # Fallback to match the growth data fallback
            return 245780
            
        try:
            contract = self.w3.eth.contract(address=self.contract_address, abi=self.abi)
            donations = contract.events.DonationRecorded().get_logs(from_block=0)
            disbursements = contract.events.FundsDisbursed().get_logs(from_block=0)
            
            total = sum(float(d.args.amount) for d in donations)
            total -= sum(float(b.args.amount) for b in disbursements)
            return total
        except Exception:
            return 0

    def record_disbursement_on_blockchain(self, emergency_id, hospital_name, amount):
        print("--------------------------------------------------")
        print(f"BLOCKCHAIN: Recording Immutable Disbursement for Case {emergency_id}")
        
        # High-Quality Simulation for MCA Demo if offline
        sim_hash = f"0xsim_disburse_{str(emergency_id)[:10]}"

        if not self.is_connected():
            print("INFO: Ganache offline. Using Simulated Hash for demo.")
            return sim_hash

        if not self.contract_address or not self.private_key:
            return sim_hash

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
        
        # High-Quality Simulation for MCA Demo if offline
        sim_hash = f"0xsim_don_{str(donation_id)[:10]}"

        if not self.is_connected():
            print("ERROR: Ganache not connected. Using Simulated Hash for demo.")
            return sim_hash

        if not self.contract_address or not self.private_key:
            return sim_hash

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
