<?php

namespace App\Http\Controllers;

use App\Models\Order;
use App\Models\Product;
use Illuminate\Http\Request;
use App\Http\Requests\StoreOrderRequest;
use App\Http\Requests\UpdateOrderRequest;

class OrderController extends Controller
{
    public function index(Request $request)
    {
        $orders = $request->user()
            ->orders()
            ->with('product')
            ->latest()
            ->get();

        return response()->json($orders);
    }

    public function store(StoreOrderRequest $request)
    {
        $data = $request->validated();

        $product = Product::find($data['product_id']);

        if ($product->stok < $data['jumlah']) {
            return response()->json([
                'message' => 'Stok produk tidak mencukupi'
            ], 422);
        }

        $data['total_harga'] = $product->harga * $data['jumlah'];

        $order = $request->user()
            ->orders()
            ->create($data);

        return response()->json(
            $order->load('product'),
            201
        );
    }

    public function show(Request $request, $id)
    {
        $order = $this->findOwnedOrder($request, $id);

        return response()->json($order->load('product'));
    }

    public function update(UpdateOrderRequest $request, $id)
    {
        $order = $this->findOwnedOrder($request, $id);

        $data = $request->validated();

        if (isset($data['product_id']) || isset($data['jumlah'])) {
            $productId = $data['product_id'] ?? $order->product_id;
            $jumlah = $data['jumlah'] ?? $order->jumlah;

            $product = Product::find($productId);

            if ($product->stok < $jumlah) {
                return response()->json([
                    'message' => 'Stok produk tidak mencukupi'
                ], 422);
            }

            $data['total_harga'] = $product->harga * $jumlah;
        }

        $order->update($data);

        return response()->json($order->load('product'));
    }

    public function destroy(Request $request, $id)
    {
        $order = $this->findOwnedOrder($request, $id);

        $order->delete();

        return response()->json([
            'message' => 'Pesanan berhasil dihapus'
        ]);
    }

    private function findOwnedOrder(Request $request, $id)
    {
        $order = Order::find($id);

        if (! $order) {
            abort(404, 'Pesanan tidak ditemukan');
        }

        if ($order->user_id != $request->user()->id) {
            abort(403, 'Anda tidak memiliki izin untuk mengubah pesanan ini');
        }

        return $order;
    }
}