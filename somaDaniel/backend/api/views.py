# api/views.py
from rest_framework import viewsets
from .models import Product, Order
from .serializers import ProductSerializer, OrderSerializer

class ProductViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Product.objects.all()
    serializer_class = ProductSerializer

class OrderViewSet(viewsets.ModelViewSet):
    queryset = Order.objects.all()
    serializer_class = OrderSerializer

    def get_queryset(self):
        # Retorna apenas os pedidos do usuário autenticado
        return Order.objects.filter(user=self.request.user)

    def perform_create(self, serializer):
        # Cria o pedido com o usuário autenticado
        serializer.save(user=self.request.user)
