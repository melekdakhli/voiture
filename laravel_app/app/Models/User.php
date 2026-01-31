<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;
use Tymon\JWTAuth\Contracts\JWTSubject;

class User extends Authenticatable implements JWTSubject
{
    use HasApiTokens, HasFactory, Notifiable;

  protected $fillable = [
    'fname',
    'lname',
    'email',
    'password',
    'nbr_tel',
    'cin',
    'status'
];


    // Méthodes obligatoires pour JWTSubject
    public function getJWTIdentifier()
    {
        return $this->getKey();
    }

    public function getJWTCustomClaims()
    {
        return [];
    }

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected $casts = [
        'email_verified_at' => 'datetime',
        'password' => 'hashed',
    ];

    public function voitures()
    {
        return $this->hasMany(Voiture::class);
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
        return $this->hasMany(Assurance::class);
    }

    public function carteGrises()
    {
        return $this->hasMany(CarteGrise::class);
    }
}
