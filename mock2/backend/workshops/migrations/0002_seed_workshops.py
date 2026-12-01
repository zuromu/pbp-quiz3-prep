import datetime
from decimal import Decimal

from django.contrib.auth.hashers import make_password
from django.db import migrations

# Practice accounts for this local mock only.
USERS = [("student", "pbp-quiz3"), ("gardener", "pbp-quiz3")]

WORKSHOPS = [
    ("gardener", "Balcony Tomatoes 101", "Planting", "25000.00", datetime.date(2027, 1, 9), 20, False,
     "Grow tomatoes in pots on a small balcony."),
    ("gardener", "Compost From Kitchen Scraps", "Composting", "0.00", datetime.date(2027, 1, 16), 50, True,
     "A free online session about home compost."),
    ("gardener", "Saving Chili Seeds", "Seeds", "15000.00", datetime.date(2027, 1, 23), 15, False, ""),
    ("student", "Harvest Day at the Faculty Garden", "Harvesting", "10000.00", datetime.date(2027, 2, 6), 30, False,
     "Bring a bag. We pick what is ready and share it."),
]


def seed(apps, schema_editor):
    User = apps.get_model("auth", "User")
    Workshop = apps.get_model("workshops", "Workshop")
    users = {}
    for username, password in USERS:
        users[username] = User.objects.create(username=username, password=make_password(password))
    for host, title, category, price, date, capacity, online, description in WORKSHOPS:
        Workshop.objects.create(
            host=users[host],
            title=title,
            category=category,
            price=Decimal(price),
            date=date,
            capacity=capacity,
            is_online=online,
            description=description,
        )


def unseed(apps, schema_editor):
    apps.get_model("auth", "User").objects.filter(username__in=[u for u, _ in USERS]).delete()


class Migration(migrations.Migration):
    dependencies = [
        ("workshops", "0001_initial"),
        ("auth", "0012_alter_user_first_name_max_length"),
    ]
    operations = [migrations.RunPython(seed, unseed)]
