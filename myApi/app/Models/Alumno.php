<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\Departamento;

class Alumno extends Model
{
    use HasFactory;

    protected $fillable = [
        'matricula',
        'nombre',
        'apellido_paterno',
        'apellido_materno',
        'carrera',
        'departamento_id',
        'area_id',
        'user_id'
    ];

    // Relaciones
    public function departamento()
    {
        return $this->belongsTo(Departamento::class);
    }

    public function area()
    {
        return $this->belongsTo(Area::class);
    }

    public function horasTrabajadas()
    {
        return $this->hasMany(HoraTrabajada::class);
    }
    public function user()
    {
        return $this->belongsTo(User::class);
    }
    public function planesTrabajo() // Cambiado a plural
    {
        return $this->belongsToMany(PlanTrabajo::class, 'alumno_plan_trabajo')
            ->withPivot('horas_completadas', 'fecha_inicio', 'fecha_fin');
    }
}
