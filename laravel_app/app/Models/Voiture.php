<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Voiture extends Model
{
    use HasFactory;

     protected $fillable = [
        'marque',
        'modele',
        'immatriculation',
        'annee',
        'user_id',
        'chevaux',
        'carburant',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function carburants()
    {
        return $this->hasMany(Carburant::class);
    }

    public function entretiens()
    {
        return $this->hasMany(Entretien::class);
    }

    public function kilometrages()
    {
        return $this->hasMany(Kilometrage::class);
    }

    public function transactions()
    {
        return $this->hasMany(Transaction::class);
    }

    public function assurances()
    {
        return $this->hasMany(Assurance::class, 'vehicule_id');
    }

    public function carteGrises()
    {
        return $this->hasMany(CarteGrise::class, 'vehicule_id');
    }
}
