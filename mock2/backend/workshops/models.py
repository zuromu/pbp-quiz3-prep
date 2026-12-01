from django.conf import settings
from django.db import models


class Workshop(models.Model):
    CATEGORY_CHOICES = [
        ("Planting", "Planting"),
        ("Composting", "Composting"),
        ("Harvesting", "Harvesting"),
        ("Seeds", "Seeds"),
    ]

    host = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="workshops"
    )
    title = models.CharField(max_length=80)
    category = models.CharField(max_length=20, choices=CATEGORY_CHOICES)
    price = models.DecimalField(max_digits=8, decimal_places=2)
    date = models.DateField()
    capacity = models.PositiveIntegerField()
    is_online = models.BooleanField(default=False)
    description = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["date"]

    def __str__(self):
        return self.title
