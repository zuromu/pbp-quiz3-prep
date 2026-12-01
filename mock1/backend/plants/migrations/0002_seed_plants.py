import datetime

from django.db import migrations

SEED = [
    ("Tomato", "Vegetable", 4, False, datetime.date(2026, 11, 2), "Needs full sun."),
    ("Basil", "Herb", 2, True, datetime.date(2026, 11, 10), None),
    ("Strawberry", "Fruit", 6, False, datetime.date(2026, 10, 21), "Water every morning."),
    ("Chili", "Vegetable", 3, False, datetime.date(2026, 11, 15), None),
    ("Orchid", "Flower", 1, True, datetime.date(2026, 9, 30), "Gift from grandma's garden club."),
]


def add_plants(apps, schema_editor):
    Plant = apps.get_model("plants", "Plant")
    for name, category, amount, indoor, planted_on, notes in SEED:
        Plant.objects.create(
            name=name,
            category=category,
            amount=amount,
            is_indoor=indoor,
            planted_on=planted_on,
            notes=notes,
        )


def remove_plants(apps, schema_editor):
    apps.get_model("plants", "Plant").objects.all().delete()


class Migration(migrations.Migration):
    dependencies = [("plants", "0001_initial")]
    operations = [migrations.RunPython(add_plants, remove_plants)]
