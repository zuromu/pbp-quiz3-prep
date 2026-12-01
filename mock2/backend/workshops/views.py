from django.shortcuts import get_object_or_404
from rest_framework import status
from rest_framework.decorators import api_view
from rest_framework.response import Response

from .models import Workshop
from .serializers import WorkshopSerializer


@api_view(["GET", "POST"])
def workshop_list(request):
    if request.method == "GET":
        workshops = Workshop.objects.select_related("host")
        category = request.query_params.get("category")
        if category:
            workshops = workshops.filter(category=category)
        return Response(WorkshopSerializer(workshops, many=True).data)

    serializer = WorkshopSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    serializer.save(host=request.user)
    return Response(serializer.data, status=status.HTTP_201_CREATED)


@api_view(["GET", "DELETE"])
def workshop_detail(request, pk):
    workshop = get_object_or_404(Workshop.objects.select_related("host"), pk=pk)

    if request.method == "GET":
        return Response(WorkshopSerializer(workshop).data)

    if workshop.host != request.user:
        return Response(
            {"detail": "Only the host can delete this workshop."},
            status=status.HTTP_403_FORBIDDEN,
        )
    workshop.delete()
    return Response(status=status.HTTP_204_NO_CONTENT)
