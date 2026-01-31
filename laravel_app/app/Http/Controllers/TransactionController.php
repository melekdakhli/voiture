<?php

namespace App\Http\Controllers;

use App\Models\Transaction;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class TransactionController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $transactions = Transaction::with(['vehicule'])
            ->where('user_id', Auth::guard('api')->id())
            ->orderBy('date_transaction', 'desc')
            ->get();

        return response()->json($transactions);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'montant' => 'required|numeric|min:0',
            'description' => 'nullable|string',
            'categorie' => 'nullable|string|max:255',
            'type_transaction' => 'required|in:Revenu,Dépense',
            'date_transaction' => 'required|date',
            'vehicule_id' => 'nullable|exists:voitures,id',
        ]);

        $transaction = Transaction::create([
            'montant' => $request->montant,
            'description' => $request->description,
            'categorie' => $request->categorie,
            'type_transaction' => $request->type_transaction,
            'date_transaction' => $request->date_transaction,
            'vehicule_id' => $request->vehicule_id,
            'user_id' => Auth::guard('api')->id(),
        ]);

        return response()->json($transaction->load('vehicule'), 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        $transaction = Transaction::with('vehicule')
            ->where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);

        return response()->json($transaction);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        $transaction = Transaction::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);

        $request->validate([
            'montant' => 'required|numeric|min:0',
            'description' => 'nullable|string',
            'categorie' => 'nullable|string|max:255',
            'type_transaction' => 'required|in:Revenu,Dépense',
            'date_transaction' => 'required|date',
            'vehicule_id' => 'nullable|exists:voitures,id',
        ]);

        $transaction->update($request->all());

        return response()->json($transaction->load('vehicule'));
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        $transaction = Transaction::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);
        
        $transaction->delete();

        return response()->json(['message' => 'Transaction supprimée avec succès']);
    }
}
