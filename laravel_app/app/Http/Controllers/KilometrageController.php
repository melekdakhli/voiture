<?php

namespace App\Http\Controllers;

use App\Models\Kilometrage;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class KilometrageController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $kilometrages = Kilometrage::with('vehicule')
            ->where('user_id', Auth::guard('api')->id())
            ->orderBy('date_enregistrement', 'desc')
            ->get();

        return response()->json($kilometrages);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'vehicule_id' => 'required|exists:voitures,id',
            'kilometrage_actuel' => 'required|numeric|min:0',
            'date_enregistrement' => 'required|date',
            'notes' => 'nullable|string',
        ]);

        $kilometrage = Kilometrage::create([
            'vehicule_id' => $request->vehicule_id,
            'kilometrage_actuel' => $request->kilometrage_actuel,
            'date_enregistrement' => $request->date_enregistrement,
            'notes' => $request->notes,
            'user_id' => Auth::guard('api')->id(),
        ]);

        return response()->json($kilometrage->load('vehicule'), 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        $kilometrage = Kilometrage::with('vehicule')
            ->where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);

        return response()->json($kilometrage);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        $kilometrage = Kilometrage::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);

        $request->validate([
            'vehicule_id' => 'required|exists:voitures,id',
            'kilometrage_actuel' => 'required|numeric|min:0',
            'date_enregistrement' => 'required|date',
            'notes' => 'nullable|string',
        ]);

        $kilometrage->update($request->all());

        return response()->json($kilometrage->load('vehicule'));
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        $kilometrage = Kilometrage::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);
        
        $kilometrage->delete();

        return response()->json(['message' => 'Enregistrement de kilométrage supprimé avec succès']);
    }
}
