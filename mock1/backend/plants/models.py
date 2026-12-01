from django.db import models


class Plant(models.Model):
    CATEGORY_CHOICES = [
        ("Vegetable", "Vegetable"),
        ("Fruit", "Fruit"),
        ("Herb", "Herb"),
        ("Flower", "Flower"),
    ]

    name = models.CharField(max_length=50)
    category = models.CharField(max_length=20, choices=CATEGORY_CHOICES)
    amount = models.PositiveIntegerField()
    is_indoor = models.BooleanField(default=False)
    planted_on = models.DateField()
    notes = models.TextField(blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return self.name
