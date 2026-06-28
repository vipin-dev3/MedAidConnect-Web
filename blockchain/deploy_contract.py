import json
import os
from web3 import Web3
from solcx import compile_standard, install_solc
from decouple import config

# 1. Setup Web3 & Account
RPC_URL = "http://127.0.0.1:7545" # Ganache default
w3 = Web3(Web3.HTTPProvider(RPC_URL))

# Get accounts from Ganache
account = w3.eth.accounts[0]
private_key = "" # You can get this from Ganache UI for the first account

print(f"Deploying from: {account}")

# 2. Compile Contract
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
contract_path = os.path.join(BASE_DIR, "blockchain", "contracts", "DonationLedger.sol")

with open(contract_path, "r") as file:
    contract_source_code = file.read()

print("Compiling contract...")
install_solc("0.8.0")
compiled_sol = compile_standard(
    {
        "language": "Solidity",
        "sources": {"DonationLedger.sol": {"content": contract_source_code}},
        "settings": {
            "outputSelection": {
                "*": {
                    "*": ["abi", "metadata", "evm.bytecode", "evm.sourceMap"]
                }
            }
        },
    },
    solc_version="0.8.0",
)

# 3. Extract ABI and Bytecode
bytecode = compiled_sol["contracts"]["DonationLedger.sol"]["DonationLedger"]["evm"]["bytecode"]["object"]
abi = compiled_sol["contracts"]["DonationLedger.sol"]["DonationLedger"]["abi"]

# 4. Deploy
print("Deploying to Ganache...")
DonationLedger = w3.eth.contract(abi=abi, bytecode=bytecode)

# Get nonce
nonce = w3.eth.get_transaction_count(account)

# Build transaction
transaction = DonationLedger.constructor().build_transaction(
    {
        "chainId": w3.eth.chain_id,
        "gasPrice": w3.eth.gas_price,
        "from": account,
        "nonce": nonce,
    }
)

# Sign and send
# Note: If Ganache is in automine mode and using local accounts, you might not need to sign manually if using w3.eth.accounts[0]
# But for a robust script:
# signed_txn = w3.eth.account.sign_transaction(transaction, private_key=private_key)
# tx_hash = w3.eth.send_raw_transaction(signed_txn.rawTransaction)

# Simpler for local Ganache with unlocked accounts:
tx_hash = w3.eth.send_transaction(transaction)
tx_receipt = w3.eth.wait_for_transaction_receipt(tx_hash)

print(f"Contract Deployed Successfully at: {tx_receipt.contractAddress}")

# 5. Update .env or print for manual update
print("\nUpdate your .env file with:")
print(f"BLOCKCHAIN_CONTRACT_ADDRESS={tx_receipt.contractAddress}")
print(f"BLOCKCHAIN_ADMIN_ACCOUNT={account}")
print(f"BLOCKCHAIN_PRIVATE_KEY={private_key}")
