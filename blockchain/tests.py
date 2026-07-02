from django.test import TestCase
from .services import BlockchainService
from unittest.mock import patch, MagicMock

class BlockchainServiceTest(TestCase):
    def setUp(self):
        self.service = BlockchainService()

    @patch('web3.Web3.is_connected')
    def test_is_connected(self, mock_connected):
        mock_connected.return_value = True
        self.assertTrue(self.service.is_connected())

    def test_get_blockchain_logs_fallback(self):
        # When not connected, it should return empty list or fallback (if implemented)
        # Based on analysis, get_blockchain_logs returns [] on error
        with patch.object(BlockchainService, 'is_connected', return_value=False):
            logs = self.service.get_blockchain_logs()
            self.assertEqual(logs, [])

    @patch('web3.eth.Eth.contract')
    @patch('web3.Web3.is_connected')
    def test_get_blockchain_logs_success(self, mock_connected, mock_contract):
        mock_connected.return_value = True
        mock_contract_instance = MagicMock()
        mock_contract.return_value = mock_contract_instance
        
        # Mocking event logs
        mock_event = MagicMock()
        mock_contract_instance.events.DonationRecorded.return_value.get_logs.return_value = [
            MagicMock(args=MagicMock(
                donationId="don_1",
                donorName="Donor A",
                hospitalName="Hospital X",
                amount=1000,
                timestamp=1625136000,
                emergencyId="em_1"
            ), transactionHash=b'\x01\x02\x03')
        ]
        
        logs = self.service.get_blockchain_logs()
        self.assertEqual(len(logs), 1)
        self.assertEqual(logs[0]['donor'], "Donor A")
        self.assertEqual(logs[0]['amount'], 1000)
