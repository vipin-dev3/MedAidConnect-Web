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

    @patch('web3.Web3.is_connected')
    def test_get_blockchain_logs_success(self, mock_connected):
        mock_connected.return_value = True
        
        # Create mock data in the database since get_blockchain_logs queries the DB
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
        self.assertEqual(logs[0]['amount'], 1000.0)
