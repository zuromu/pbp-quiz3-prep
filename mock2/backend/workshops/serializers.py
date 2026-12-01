import datetime

from rest_framework import serializers

from .models import Workshop


class WorkshopSerializer(serializers.ModelSerializer):
    host = serializers.ReadOnlyField(source="host.username")

    class Meta:
        model = Workshop
        fields = [
            "id",
            "title",
            "category",
            "price",
            "date",
            "capacity",
            "is_online",
            "description",
            "host",
        ]
        read_only_fields = ["id", "host"]

    def validate_price(self, value):
        if value < 0:
            raise serializers.ValidationError("Price cannot be negative.")
        return value

    def validate_capacity(self, value):
        if not 1 <= value <= 100:
            raise serializers.ValidationError("Capacity must be between 1 and 100.")
        return value

    def validate_date(self, value):
        if value < datetime.date.today():
            raise serializers.ValidationError("Date cannot be in the past.")
        return value
