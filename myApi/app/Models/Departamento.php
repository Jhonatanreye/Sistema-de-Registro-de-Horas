<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use App\Models\Alumno;

class Departamento extends Model
{
    use HasFactory;

    protected $fillable = [
        'nombre'
    ];

    // Relación con alumnos
    public function alumnos(): HasMany
    {
        return $this->hasMany(Alumno::class);
    }
}