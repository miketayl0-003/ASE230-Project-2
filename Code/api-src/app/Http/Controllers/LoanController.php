<?php

namespace App\Http\Controllers;

use App\Models\Loan;
use Illuminate\Http\Request;

class LoanController extends Controller
{
    public function store(Request $request)
    {
        $validated = $request->validate([
            'book_id' => ['required', 'integer', 'exists:books,id'],
            'user_id' => ['required', 'integer'],
            'loan_date' => ['nullable', 'date'],
        ]);

        $loan = Loan::create([
            'book_id' => $validated['book_id'],
            'user_id' => $validated['user_id'],
            'loan_date' => $validated['loan_date'] ?? now()->toDateString(),
            'return_date' => null,
        ]);

        return response()->json($loan, 201);
    }

    public function return(string $id)
    {
        $loan = Loan::findOrFail($id);
        $loan->update([
            'return_date' => now()->toDateString(),
        ]);

        return response()->json($loan, 200);
    }

    public function userLoans(string $id)
    {
        $loans = Loan::where('user_id', $id)->get();

        return response()->json($loans, 200);
    }

    public function destroy(string $id)
    {
        $loan = Loan::findOrFail($id);

        if ($loan->return_date !== null) {
            return response()->json([
                'message' => 'Cannot delete a loan that has already been returned.',
            ], 400);
        }

        $loan->delete();

        return response()->json(['deleted' => true], 200);
    }
}
