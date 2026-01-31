<?php

namespace App\Http\Controllers;

use App\Models\Entretien;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class EntretienController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $entretiens = Entretien::with('vehicule')
            ->where('user_id', Auth::guard('api')->id())
            ->orderBy('date_entretien', 'desc')
            ->get();

        return response()->json($entretiens);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'vehicule_id' => 'required|exists:voitures,id',
            'type_entretien' => 'required|string|max:255',
            'description' => 'nullable|string',
            'cout' => 'required|numeric|min:0',
            'statut' => 'required|in:Planifié,En cours,Terminé',
            'date_entretien' => 'required|date',
        ]);

        $entretien = Entretien::create([
            'vehicule_id' => $request->vehicule_id,
            'type_entretien' => $request->type_entretien,
            'description' => $request->description,
            'cout' => $request->cout,
            'statut' => $request->statut,
            'date_entretien' => $request->date_entretien,
            'user_id' => Auth::guard('api')->id(),
        ]);

        return response()->json($entretien->load('vehicule'), 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        $entretien = Entretien::with('vehicule')
            ->where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);

        return response()->json($entretien);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        $entretien = Entretien::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);

        $request->validate([
            'vehicule_id' => 'required|exists:voitures,id',
            'type_entretien' => 'required|string|max:255',
            'description' => 'nullable|string',
            'cout' => 'required|numeric|min:0',
            'statut' => 'required|in:Planifié,En cours,Terminé',
            'date_entretien' => 'required|date',
        ]);

        $entretien->update($request->all());

        return response()->json($entretien->load('vehicule'));
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        $entretien = Entretien::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);
        
        $entretien->delete();

        return response()->json(['message' => 'Entretien supprimé avec succès']);
    }
}
