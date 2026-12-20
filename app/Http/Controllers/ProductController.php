<?php

namespace App\Http\Controllers;

use App\Models\Product;
use Illuminate\Http\Request;
use App\Http\Requests\StoreProductRequest;
use App\Http\Requests\UpdateProductRequest;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

class ProductController extends Controller
{
    public function index()
    {
        return response()->json(Product::latest()->get());
    }

    public function store(StoreProductRequest $request)
    {
        $data = $request->safe()->only([
            'nama',
            'deskripsi',
            'harga',
            'stok'
        ]);

        if ($request->hasFile('gambar')) {
            $data['gambar'] = $this->storeGambar(
                $request->file('gambar')
            );
        }

        $product = Product::create($data);

        return response()->json($product, 201);
    }

    public function show($id)
    {
        return response()->json($this->findProduct($id));
    }

    public function update(UpdateProductRequest $request, $id)
    {
        $product = $this->findProduct($id);

        $data = $request->safe()->only([
            'nama',
            'deskripsi',
            'harga',
            'stok'
        ]);

        if ($request->hasFile('gambar')) {
            $this->deleteGambar($product);

            $data['gambar'] = $this->storeGambar(
                $request->file('gambar')
            );
        }

        $product->update($data);

        return response()->json($product);
    }

    public function destroy($id)
    {
        $product = $this->findProduct($id);

        $this->deleteGambar($product);
        $product->delete();

        return response()->json([
            'message' => 'Produk berhasil dihapus'
        ]);
    }

    public function gambar($id): StreamedResponse
    {
        $product = $this->findProduct($id);

           /** @var \Illuminate\Filesystem\FilesystemAdapter $disk */
        $disk = Storage::disk('local');

        if (
            ! $product->gambar ||
            ! Storage::disk('local')->exists($product->gambar)
        ) {
            abort(404, 'Gambar produk tidak ditemukan');
        }

         return $disk->response(
            $product->gambar,
            null,
            [],
            'inline'
        );
    }

    private function storeGambar(UploadedFile $file): string
    {
        return $file->store('products', 'local');
    }

    private function deleteGambar(Product $product): void
    {
        if ($product->gambar) {
            Storage::disk('local')->delete($product->gambar);
        }
    }

    private function findProduct($id)
    {
        $product = Product::find($id);

        if (! $product) {
            abort(404, 'Produk tidak ditemukan');
        }

        return $product;
    }
}