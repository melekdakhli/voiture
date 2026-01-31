<?php

namespace App\Http\Controllers;

use App\Models\Assurance;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class AssuranceController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $assurances = Assurance::where('user_id', Auth::guard('api')->id())
            ->with('vehicule')
            ->orderBy('created_at', 'desc')
            ->get();
        
        return response()->json($assurances);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'vehicule_id' => 'nullable|exists:voitures,id',
            'compagnie' => 'required|string|max:255',
            'numero_police' => 'required|string|max:255',
            'date_debut' => 'required|date',
            'date_fin' => 'required|date|after_or_equal:date_debut',
        ]);

        // Vérifier que le véhicule appartient à l'utilisateur si vehicule_id est fourni
        if ($request->vehicule_id) {
            $voiture = \App\Models\Voiture::where('id', $request->vehicule_id)
                ->where('user_id', Auth::guard('api')->id())
                ->first();
            
            if (!$voiture) {
                return response()->json([
                    'message' => 'Véhicule non trouvé ou non autorisé',
                ], 403);
            }
        }

        $assurance = Assurance::create([
            'user_id' => Auth::guard('api')->id(),
            'vehicule_id' => $request->vehicule_id,
            'compagnie' => $request->compagnie,
            'numero_police' => $request->numero_police,
            'date_debut' => $request->date_debut,
            'date_fin' => $request->date_fin,
        ]);

        return response()->json($assurance->load('vehicule'), 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        $assurance = Assurance::where('user_id', Auth::guard('api')->id())
            ->with('vehicule')
            ->findOrFail($id);

        return response()->json($assurance);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        $assurance = Assurance::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);

        $request->validate([
            'vehicule_id' => 'nullable|exists:voitures,id',
            'compagnie' => 'sometimes|required|string|max:255',
            'numero_police' => 'sometimes|required|string|max:255',
            'date_debut' => 'sometimes|required|date',
            'date_fin' => 'sometimes|required|date|after_or_equal:date_debut',
        ]);

        // Vérifier le véhicule si fourni
        if ($request->has('vehicule_id') && $request->vehicule_id) {
            $voiture = \App\Models\Voiture::where('id', $request->vehicule_id)
                ->where('user_id', Auth::guard('api')->id())
                ->first();
            
            if (!$voiture) {
                return response()->json([
                    'message' => 'Véhicule non trouvé ou non autorisé',
                ], 403);
            }
        }

        $assurance->update($request->all());

        return response()->json($assurance->load('vehicule'));
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        $assurance = Assurance::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);
            
        $assurance->delete();

        return response()->json(['message' => 'Assurance supprimée avec succès']);
    }
}
