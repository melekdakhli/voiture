<?php

namespace App\Http\Controllers;

use App\Models\Voiture;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class VoitureController extends Controller
{
    /**
     * Afficher toutes les voitures de l'utilisateur connecté
     */
    public function index()
    {
        $voitures = Voiture::where('user_id', Auth::guard('api')->id())
            ->orderBy('created_at', 'desc')
            ->get();
        
        return response()->json($voitures);
    }

    /**
     * Créer une nouvelle voiture
     */
    public function store(Request $request)
    {
        $this->validate(
            $request,
            [
                'marque' => 'required|string|max:255',
                'immatriculation' => 'required|string|max:255|unique:voitures,immatriculation',
                'modele' => 'required|string|max:255',
                'annee' => 'required|date',
                // Supprimer 'user_id' de la validation - il sera récupéré automatiquement
                'chevaux' => 'required|string|max:255',
                'carburant' => 'required|string|max:255',
            ]
        );

        // Récupérer user_id automatiquement depuis le token JWT
        $voiture = Voiture::create([
            'marque' => $request->marque,
            'modele' => $request->modele,
            'immatriculation' => $request->immatriculation,
            'annee' => $request->annee,
            'chevaux' => $request->chevaux,
            'carburant' => $request->carburant,
            'user_id' => Auth::guard('api')->id(), // Récupéré automatiquement
        ]);

        return response()->json($voiture, 201);
    }

    /**
     * Afficher une voiture spécifique
     */
    public function show(string $id)
    {
        $voiture = Voiture::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);
        
        return response()->json($voiture);
    }

    /**
     * Modifier une voiture existante
     */
    public function update(Request $request, Voiture $voiture)
    {
        // Vérifier que la voiture appartient à l'utilisateur connecté
        if ($voiture->user_id !== Auth::guard('api')->id()) {
            return response()->json(['message' => 'Non autorisé'], 403);
        }

        $request->validate([
            'marque' => 'sometimes|required|string|max:255',
            'immatriculation' => 'sometimes|required|string|max:255|unique:voitures,immatriculation,' . $voiture->id,
            'modele' => 'sometimes|required|string|max:255',
            'annee' => 'sometimes|required|date',
            'chevaux' => 'sometimes|required|string|max:255',
            'carburant' => 'sometimes|required|string|max:255',
        ]);

        $voiture->update($request->all());
        return response()->json($voiture);
    }

    /**
     * Supprimer une voiture
     */
    public function destroy(Voiture $voiture)
    {
        // Vérifier que la voiture appartient à l'utilisateur connecté
        if ($voiture->user_id !== Auth::guard('api')->id()) {
            return response()->json(['message' => 'Non autorisé'], 403);
        }

        $voiture->delete();
        return response()->json(['message' => 'Voiture supprimée avec succès ✅']);
    }

    /**
     * Récupère toutes les voitures d'un utilisateur spécifique
     */
    public function voiture($id) {
        // Vérifier que l'utilisateur demande ses propres voitures
        if ($id != Auth::guard('api')->id()) {
            return response()->json(['message' => 'Non autorisé'], 403);
        }
        
        $voitures = Voiture::where('user_id', $id)->get();
        return response()->json($voitures);
    }
}