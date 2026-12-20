<?php

namespace App\Http\Controllers;

use App\Models\Loan;
use Illuminate\Http\Request;
use App\Http\Requests\StoreLoanRequest;
use App\Http\Requests\UpdateLoanRequest;

class LoanController extends Controller
{
    // GET /api/loans
    public function index(Request $request)
    {
        $loans = $request->user()
            ->loans()
            ->with('book')
            ->latest()
            ->get();

        return response()->json($loans);
    }

    // POST /api/loans
    public function store(StoreLoanRequest $request)
    {
        $loan = $request->user()
            ->loans()
            ->create($request->validated());

        return response()->json(
            $loan->load('book'),
            201
        );
    }

    // GET /api/loans/{id}
    public function show(Request $request, $id)
    {
        $loan = $this->findOwnedLoan($request, $id);

        return response()->json($loan->load('book'));
    }

    // PATCH /api/loans/{id}
    public function update(UpdateLoanRequest $request, $id)
    {
        $loan = $this->findOwnedLoan($request, $id);

        $loan->update($request->validated());

        return response()->json($loan->load('book'));
    }

    // DELETE /api/loans/{id}
    public function destroy(Request $request, $id)
    {
        $loan = $this->findOwnedLoan($request, $id);

        $loan->delete();

        return response()->json([
            'message' => 'Peminjaman berhasil dihapus'
        ]);
    }

    // Mencari peminjaman milik pengguna
    private function findOwnedLoan(Request $request, $id)
    {
        $loan = Loan::find($id);

        if (! $loan) {
            abort(404, 'Peminjaman tidak ditemukan');
        }

        if ($loan->user_id != $request->user()->id) {
            abort(403, 'Anda tidak memiliki izin untuk mengubah peminjaman ini');
        }

        return $loan;
    }
}