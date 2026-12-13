import razorpay

from django.conf import settings


client = razorpay.Client(

    auth=(

        settings.RAZORPAY_KEY_ID,

        settings.RAZORPAY_KEY_SECRET

    )

)


def create_order(

        amount

):

    amount_paise = int(

        float(amount) * 100

    )

    order = client.order.create(

        {

            "amount":

                amount_paise,

            "currency":

                "INR",

            "payment_capture":

                1

        }

    )

    return order


def verify_signature(

        razorpay_order_id,

        razorpay_payment_id,

        razorpay_signature

):

    params = {

        "razorpay_order_id":

            razorpay_order_id,

        "razorpay_payment_id":

            razorpay_payment_id,

        "razorpay_signature":

            razorpay_signature

    }

    client.utility.verify_payment_signature(

        params

    )

    return True
