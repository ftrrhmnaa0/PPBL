<?php

namespace App\Http\Controllers;

use App\Models\Book;
use Illuminate\Http\Request;
use App\Http\Requests\StoreBookRequest;
use App\Http\Requests\UpdateBookRequest;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

class BookController extends Controller
{
    // GET /api/books
    public function index()
    {
        return response()->json(Book::latest()->get());
    }

    // POST /api/books
    public function store(StoreBookRequest $request)
    {
        $data = $request->safe()->only([
            'judul',
            'penulis',
            'penerbit',
            'tahun_terbit',
            'stok'
        ]);

        if ($request->hasFile('cover')) {
            $data['cover'] = $this->storeCover(
                $request->file('cover')
            );
        }

        $book = Book::create($data);

        return response()->json($book, 201);
    }

    // GET /api/books/{id}
    public function show($id)
    {
        return response()->json($this->findBook($id));
    }

    // PATCH /api/books/{id}
    public function update(UpdateBookRequest $request, $id)
    {
        $book = $this->findBook($id);

        $data = $request->safe()->only([
            'judul',
            'penulis',
            'penerbit',
            'tahun_terbit',
            'stok'
        ]);

        if ($request->hasFile('cover')) {
            $this->deleteCover($book);

            $data['cover'] = $this->storeCover(
                $request->file('cover')
            );
        }

        $book->update($data);

        return response()->json($book);
    }

    // DELETE /api/books/{id}
    public function destroy($id)
    {
        $book = $this->findBook($id);

        $this->deleteCover($book);
        $book->delete();

        return response()->json([
            'message' => 'Buku berhasil dihapus'
        ]);
    }

    public function cover($id): StreamedResponse
    {
        $book = $this->findBook($id);

        /** @var \Illuminate\Filesystem\FilesystemAdapter $disk */
        $disk = Storage::disk('local');

        if (
            ! $book->cover ||
            ! $disk->exists($book->cover)
        ) {
            abort(404, 'Sampul buku tidak ditemukan');
        }

        return $disk->response(
            $book->cover,
            null,
            [],
            'inline'
        );
    }

    private function storeCover(UploadedFile $file): string
    {
        return $file->store('books', 'local');
    }

    private function deleteCover(Book $book): void
    {
        if ($book->cover) {
            Storage::disk('local')->delete($book->cover);
        }
    }

    private function findBook($id)
    {
        $book = Book::find($id);

        if (! $book) {
            abort(404, 'Buku tidak ditemukan');
        }

        return $book;
    }
}