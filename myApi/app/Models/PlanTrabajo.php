<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class PlanTrabajo extends Model
{
    protected $table = 'plan_trabajo';
    
    protected $fillable = [
        'nombre', 
        'horas_requeridas',
        'descripcion'
    ];

    public function alumnos()
    {
        return $this->belongsToMany(Alumno::class, 'alumno_plan_trabajo')
                    ->withPivot('horas_completadas', 'fecha_inicio', 'fecha_fin');
    }
}