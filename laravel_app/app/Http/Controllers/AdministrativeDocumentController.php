<?php

namespace App\Http\Controllers;

use App\Models\AdministrativeDocument;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class AdministrativeDocumentController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $documents = AdministrativeDocument::where('user_id', Auth::guard('api')->id())
            ->orderBy('created_at', 'desc')
            ->get();
        
        return response()->json($documents);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'titre' => 'required|string|max:255',
            'description' => 'nullable|string',
            'responsable' => 'nullable|string|max:255',
            'priorite' => 'string|in:Normal,Urgent,Élevée',
            'date' => 'required|date',
        ]);

        $document = AdministrativeDocument::create([
            'user_id' => Auth::guard('api')->id(),
            'titre' => $request->titre,
            'description' => $request->description,
            'responsable' => $request->responsable,
            'priorite' => $request->priorite ?? 'Normal',
            'date' => $request->date,
        ]);

        return response()->json($document, 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        $document = AdministrativeDocument::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);

        return response()->json($document);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        $document = AdministrativeDocument::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);

        $request->validate([
            'titre' => 'sometimes|required|string|max:255',
            'description' => 'nullable|string',
            'responsable' => 'nullable|string|max:255',
            'priorite' => 'sometimes|string|in:Normal,Urgent,Élevée',
            'date' => 'sometimes|required|date',
        ]);

        $document->update($request->all());

        return response()->json($document);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        $document = AdministrativeDocument::where('user_id', Auth::guard('api')->id())
            ->findOrFail($id);
            
        $document->delete();

        return response()->json(['message' => 'Document supprimé avec succès']);
    }
}
