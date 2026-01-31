<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\VoitureController;
/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "api" middleware group. Make something great!
|
*/

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [App\Http\Controllers\AuthController::class, 'login']);
Route::post('attente', [\App\Http\Controllers\AuthController::class, 'attente']);

Route::middleware('auth:api')->group(function () {
    Route::get('user', [\App\Http\Controllers\AuthController::class, 'user']);
    Route::post('logout', [\App\Http\Controllers\AuthController::class, 'logout']);
    Route::post('refreshToken', [\App\Http\Controllers\AuthController::class, 'refreshToken']);
    
    // Routes pour les voitures
    Route::resource('voitures', VoitureController::class);
    
    // Routes pour le carburant
    Route::resource('carburants', \App\Http\Controllers\CarburantController::class);
    
    // Routes pour les entretiens
    Route::resource('entretiens', \App\Http\Controllers\EntretienController::class);
    
    // Routes pour le kilométrage
    Route::resource('kilometrages', \App\Http\Controllers\KilometrageController::class);
    
    // Routes pour les transactions
    Route::resource('transactions', \App\Http\Controllers\TransactionController::class);

    // Routes pour les assurances
    Route::resource('assurances', \App\Http\Controllers\AssuranceController::class);
    
    // Routes pour les cartes grises
    Route::resource('carte-grise', \App\Http\Controllers\CarteGriseController::class);

    // Routes pour les documents administratifs
    Route::resource('administrative-documents', \App\Http\Controllers\AdministrativeDocumentController::class);
});
