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
        with patch.object(BlockchainService, 'is_connected', return_value=False):
            logs = self.service.get_blockchain_logs()
            self.assertEqual(logs, [])

    @patch('web3.Web3.is_connected')
    def test_get_blockchain_logs_success(self, mock_connected):
        mock_connected.return_value = True
        from accounts.models import User
        from donations.models import PoolDonation
        from decimal import Decimal
        
        user = User.objects.create_user(username="test_donor", password="password123")
        PoolDonation.objects.create(
            donor=user,
            amount=Decimal("1000.00"),
            status="SUCCESS",
            blockchain_hash="0x123"
        )
        
        logs = self.service.get_blockchain_logs()
        self.assertEqual(len(logs), 1)
        self.assertEqual(logs[0]['donor'], "test_donor")

    def test_record_pool_deposit_simulation(self):
        # Test the fallback simulation when not connected
        with patch.object(BlockchainService, 'is_connected', return_value=False):
            tx_hash = self.service.record_pool_deposit("don_123", "donor_name", 100.0)
            self.assertIn("0xsim_pool", tx_hash)

    def test_record_emergency_donation_simulation(self):
        with patch.object(BlockchainService, 'is_connected', return_value=False):
            tx_hash = self.service.record_emergency_donation(
                "don_456", "donor", "hosp", "em_1", "em_title", 50.0
            )
            self.assertIn("0xsim_direct", tx_hash)
