<?php

namespace App\Http\Controllers;

use App\Models\Carburant;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class CarburantController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $carburants = Carburant::with('vehicule')
            ->where('user_id', Auth::guard('api')->id())
            ->orderBy('date_recharge', 'desc')
            ->get();

        return response()->json($carburants);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'vehicule_id' => 'required|exists:voitures,id',
            'type_carburant' => 'required|in:Essence,Diesel',
            'quantite_litres' => 'required|numeric|min:0',
            'prix_total' => 'required|numeric|min:0',
            'date_recharge' => 'required|date',
        ]);

        $carburant = Carburant::create([
            'vehicule_id' => $request->vehicule_id,
            'type_carburant' => $request->type_carburant,
            'quantite_litres' => $request->quantite_litres,
            'prix_total' => $request->prix_total,
            'date_recharge' => $request->date_recharge,
            'user_id' => Auth::guard('api')->id(),
        ]);

        return response()->json($carburant->load('vehicule'), 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        $carburant = Carburant::with('vehicule')
            ->where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);

        return response()->json($carburant);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        $carburant = Carburant::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);

        $request->validate([
            'vehicule_id' => 'required|exists:voitures,id',
            'type_carburant' => 'required|in:Essence,Diesel',
            'quantite_litres' => 'required|numeric|min:0',
            'prix_total' => 'required|numeric|min:0',
            'date_recharge' => 'required|date',
        ]);

        $carburant->update($request->all());

        return response()->json($carburant->load('vehicule'));
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        $carburant = Carburant::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);
        
        $carburant->delete();

        return response()->json(['message' => 'Recharge supprimée avec succès']);
    }
}
