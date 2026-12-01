from django.shortcuts import get_object_or_404
from rest_framework import status
from rest_framework.decorators import api_view
from rest_framework.response import Response

from .models import Plant
from .serializers import PlantSerializer


@api_view(["GET", "POST"])
def plant_list(request):
    if request.method == "GET":
        plants = Plant.objects.all()
        return Response(PlantSerializer(plants, many=True).data)

    serializer = PlantSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    serializer.save()
    return Response(serializer.data, status=status.HTTP_201_CREATED)


@api_view(["GET"])
def plant_detail(request, pk):
    plant = get_object_or_404(Plant, pk=pk)
    return Response(PlantSerializer(plant).data)
