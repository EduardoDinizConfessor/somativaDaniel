# api/serializers.py
from rest_framework import serializers
from .models import Product, Order, OrderItem

class ProductSerializer(serializers.ModelSerializer):
    class Meta:
        model = Product
        fields = ('id', 'name', 'description', 'price', 'category', 'image_url')

class OrderItemSerializer(serializers.ModelSerializer):
    product = serializers.PrimaryKeyRelatedField(queryset=Product.objects.all())
    product_detail = ProductSerializer(source='product', read_only=True)

    class Meta:
        model = OrderItem
        fields = ('id', 'product', 'product_detail', 'quantity', 'price')

class OrderSerializer(serializers.ModelSerializer):
    items = OrderItemSerializer(many=True)

    class Meta:
        model = Order
        fields = ('id', 'user', 'created_at', 'subtotal', 'delivery_fee', 'total', 'cep', 'street', 'number', 'neighborhood', 'city', 'state', 'items')
        read_only_fields = ('user', 'created_at', 'subtotal', 'delivery_fee', 'total')

    def create(self, validated_data):
        items_data = validated_data.pop('items')
        user = self.context['request'].user  # Usuário autenticado

        # Calcula subtotal a partir dos produtos
        subtotal = 0
        for item in items_data:
            product = Product.objects.get(pk=item['product'].id)
            subtotal += product.price * item['quantity']

        # Calcula o frete: frete grátis se o subtotal for maior que 100
        delivery_fee = 0 if subtotal >= 100 else 12
        total = subtotal + delivery_fee

        # Cria o pedido
        order = Order.objects.create(
            user=user,
            subtotal=subtotal,
            delivery_fee=delivery_fee,
            total=total,
            **validated_data
        )

        # Cria os itens do pedido
        for item in items_data:
            product = Product.objects.get(pk=item['product'].id)
            OrderItem.objects.create(
                order=order,
                product=product,
                quantity=item['quantity'],
                price=product.price
            )

        return order
