import requests
from django.conf import settings
import logging

logger = logging.getLogger(__name__)

class PinataIPFSService:
    """
    Service to interact with Pinata IPFS API
    """
    PINATA_BASE_URL = "https://api.pinata.cloud"

    @classmethod
    def upload_file(cls, file_path_or_obj, file_name=None):
        """
        Uploads a file to IPFS via Pinata.
        Returns the IPFS CID (Hash).
        """
        url = f"{cls.PINATA_BASE_URL}/pinning/pinFileToIPFS"
        
        headers = {
            'Authorization': f'Bearer {settings.PINATA_JWT}'
        }

        # If it's a path, open it. If it's a file object, use it directly.
        if isinstance(file_path_or_obj, str):
            files = {
                'file': (file_name or "file", open(file_path_or_obj, 'rb'))
            }
        else:
            files = {
                'file': (file_name or "file", file_path_or_obj)
            }

        try:
            response = requests.post(url, files=files, headers=headers)
            response.raise_for_status()
            data = response.json()
            cid = data.get("IpfsHash")
            logger.info(f"File uploaded to IPFS. CID: {cid}")
            return cid
        except Exception as e:
            logger.error(f"Error uploading to IPFS: {str(e)}")
            return None

    @classmethod
    def get_gateway_url(cls, cid):
        """
        Returns a public gateway URL for the given CID.
        """
        return f"https://gateway.pinata.cloud/ipfs/{cid}"
