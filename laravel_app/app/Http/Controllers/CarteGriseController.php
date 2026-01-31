<?php

namespace App\Http\Controllers;

use App\Models\CarteGrise;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class CarteGriseController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $cartes = CarteGrise::where('user_id', Auth::guard('api')->id())
            ->with('vehicule')
            ->orderBy('created_at', 'desc')
            ->get();
        
        return response()->json($cartes);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'vehicule_id' => 'nullable|exists:voitures,id',
            'numero_serie' => 'required|string|max:255|unique:carte_grises,numero_serie',
            'proprietaire' => 'required|string|max:255',
            'adresse' => 'nullable|string',
            'puissance_fiscale' => 'required|string|max:255',
            'date_emission' => 'required|date',
            'date_expiration' => 'required|date|after_or_equal:date_emission',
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

        $carte = CarteGrise::create([
            'user_id' => Auth::guard('api')->id(),
            'vehicule_id' => $request->vehicule_id,
            'numero_serie' => $request->numero_serie,
            'proprietaire' => $request->proprietaire,
            'adresse' => $request->adresse,
            'puissance_fiscale' => $request->puissance_fiscale,
            'date_emission' => $request->date_emission,
            'date_expiration' => $request->date_expiration,
        ]);

        return response()->json($carte->load('vehicule'), 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        $carte = CarteGrise::where('user_id', Auth::guard('api')->id())
            ->with('vehicule')
            ->findOrFail($id);

        return response()->json($carte);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        $carte = CarteGrise::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);

        $request->validate([
            'vehicule_id' => 'nullable|exists:voitures,id',
            'numero_serie' => 'sometimes|required|string|max:255|unique:carte_grises,numero_serie,' . $id,
            'proprietaire' => 'sometimes|required|string|max:255',
            'adresse' => 'nullable|string',
            'puissance_fiscale' => 'sometimes|required|string|max:255',
            'date_emission' => 'sometimes|required|date',
            'date_expiration' => 'sometimes|required|date|after_or_equal:date_emission',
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

        $carte->update($request->all());

        return response()->json($carte->load('vehicule'));
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        $carte = CarteGrise::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);
            
        $carte->delete();

        return response()->json(['message' => 'Carte grise supprimée avec succès']);
    }
}

