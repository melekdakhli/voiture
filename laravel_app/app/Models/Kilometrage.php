<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Kilometrage extends Model
{
    use HasFactory;

    protected $fillable = [
        'vehicule_id',
        'kilometrage_actuel',
        'date_enregistrement',
        'user_id',
        'notes',
    ];

    protected $casts = [
        'date_enregistrement' => 'date',
        'kilometrage_actuel' => 'decimal:0',
    ];

    public function vehicule()
    {
        return $this->belongsTo(Voiture::class, 'vehicule_id');
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}

