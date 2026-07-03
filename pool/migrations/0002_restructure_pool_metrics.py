from django.db import migrations, models

class Migration(migrations.Migration):

    dependencies = [
        ('pool', '0001_initial'),
    ]

    operations = [
        migrations.RenameField(
            model_name='emergencypool',
            old_name='total_donations',
            new_name='total_received',
        ),
        migrations.RenameField(
            model_name='emergencypool',
            old_name='total_released',
            new_name='total_disbursed',
        ),
    ]
