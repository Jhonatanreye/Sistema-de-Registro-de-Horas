<?php

namespace App\Http\Controllers;

use App\Models\Alumno;
use App\Models\PlanTrabajo;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class AlumnoController extends Controller
{
    // Obtener todos los alumnos (paginados)
    public function index(Request $request)
    {
        try {
            $perPage = $request->input('per_page', 15);
            $allowedSorts = ['nombre', 'matricula', 'carrera', 'id']; // agrega los campos válidos
            $sortBy = $request->input('sort_by', 'nombre');
            if (!in_array($sortBy, $allowedSorts)) {
                $sortBy = 'nombre';
            }
            $sortOrder = $request->input('sort_order', 'asc');

            $query = Alumno::with(['departamento:id,nombre', 'area:id,nombre', 'planesTrabajo:id,nombre,horas_requeridas'])
                ->orderBy($sortBy, $sortOrder);

            // Búsqueda
            if ($request->has('search')) {
                $query->where(function ($q) use ($request) {
                    $q->where('nombre', 'like', '%' . $request->search . '%')
                        ->orWhere('matricula', 'like', '%' . $request->search . '%');
                });
            }

            $alumnos = $query->paginate($perPage);

            return response()->json([
                'data' => $alumnos->items(),
                'meta' => [
                    'total' => $alumnos->total(),
                    'per_page' => $alumnos->perPage(),
                    'current_page' => $alumnos->currentPage(),
                    'last_page' => $alumnos->lastPage(),
                ]
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ], 500);
        }
    }

    // Crear un nuevo alumno
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'matricula' => 'required|unique:alumnos|max:20',
            'nombre' => 'required|max:100',
            'apellido_paterno' => 'required|max:100',
            'apellido_materno' => 'nullable|max:100',
            'carrera' => 'required|max:100',
            'departamento_id' => 'nullable|exists:departamentos,id',
            'area_id' => 'nullable|exists:areas,id',
            'plan_trabajo_id' => 'nullable|exists:plan_trabajo,id'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'error' => $validator->errors()
            ], 422);
        }

        $alumno = DB::transaction(function () use ($request) {
            $alumno = Alumno::create($request->except('plan_trabajo_id'));

            // Asignar plan si se especificó
            if ($request->has('plan_trabajo_id')) {
                $alumno->planesTrabajo()->attach($request->plan_trabajo_id, [
                    'fecha_inicio' => now(),
                    'fecha_fin' => now()->addMonths(6),
                    'horas_completadas' => 0
                ]);
            }

            return $alumno;
        });

        return response()->json([
            'message' => 'Alumno creado exitosamente',
            'data' => $alumno->load(['departamento', 'area', 'planesTrabajo'])
        ], 201);
    }

    // Obtener un alumno específico
    public function show($id)
    {
        $alumno = Alumno::with([
            'departamento:id,nombre',
            'area:id,nombre',
            'planesTrabajo:id,nombre,horas_requeridas',
            'horasTrabajadas' => function ($query) {
                $query->orderBy('fecha', 'desc')->limit(5);
            }
        ])->findOrFail($id);

        return response()->json([
            'data' => $alumno
        ]);
    }

    // Actualizar un alumno
    public function update(Request $request, $id)
    {
        $alumno = Alumno::findOrFail($id);

        $validator = Validator::make($request->all(), [
            'matricula' => 'required|max:20|unique:alumnos,matricula,' . $alumno->id,
            'nombre' => 'required|max:100',
            'apellido_paterno' => 'required|max:100',
            'apellido_materno' => 'nullable|max:100',
            'carrera' => 'required|max:100',
            'departamento_id' => 'nullable|exists:departamentos,id',
            'area_id' => 'nullable|exists:areas,id'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'error' => $validator->errors()
            ], 422);
        }

        $alumno->update($request->all());

        return response()->json([
            'message' => 'Alumno actualizado exitosamente',
            'data' => $alumno->fresh(['departamento', 'area'])
        ]);
    }

    // Eliminar un alumno
    public function destroy($id)
    {
        $alumno = Alumno::withCount(['horasTrabajadas', 'planesTrabajo'])->findOrFail($id);

        if ($alumno->horas_trabajadas_count > 0 || $alumno->planes_trabajo_count > 0) {
            return response()->json([
                'message' => 'No se puede eliminar el alumno porque tiene registros asociados',
                'horas_trabajadas' => $alumno->horas_trabajadas_count,
                'planes_trabajo' => $alumno->planes_trabajo_count
            ], 422);
        }

        $alumno->delete();

        return response()->json([
            'message' => 'Alumno eliminado exitosamente'
        ], 204);
    }

    // Método adicional: Progreso de horas
    public function progresoHoras($id)
    {
        $alumno = Alumno::with(['planesTrabajo' => function ($query) {
            $query->select('plan_trabajo.id', 'nombre', 'horas_requeridas')
                ->withPivot('horas_completadas', 'fecha_inicio', 'fecha_fin');
        }])->findOrFail($id);

        $progreso = $alumno->planesTrabajo->map(function ($plan) {
            return [
                'plan_id' => $plan->id,
                'nombre' => $plan->nombre,
                'horas_requeridas' => $plan->horas_requeridas,
                'horas_completadas' => $plan->pivot->horas_completadas,
                'porcentaje' => round(($plan->pivot->horas_completadas / $plan->horas_requeridas) * 100, 2) . '%',
                'fecha_inicio' => $plan->pivot->fecha_inicio,
                'fecha_fin' => $plan->pivot->fecha_fin
            ];
        });

        return response()->json([
            'alumno_id' => $alumno->id,
            'nombre' => $alumno->nombre_completo,
            'progreso' => $progreso
        ]);
    }

    // Obtener planes de trabajo del alumno con información del departamento
    public function planesTrabajoConDepartamento($alumnoId)
    {
        try {
            $alumno = Alumno::with(['planesTrabajo'])->findOrFail($alumnoId);
            
            $planes = $alumno->planesTrabajo->map(function ($plan) {
                return [
                    'id' => $plan->id,
                    'nombre' => $plan->nombre,
                    'horas_completadas' => $plan->pivot->horas_completadas,
                    'horas_requeridas' => $plan->horas_requeridas,
                ];
            });
            
            return response()->json([
                'success' => true,
                'data' => $planes,
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al obtener los planes de trabajo: ' . $e->getMessage(),
            ], 500);
        }
    }

    // Obtener horas trabajadas por mes
    public function horasPorMes($alumnoId)
    {
        try {
            $horasPorMes = DB::table('horas_trabajadas')
                ->selectRaw('YEAR(fecha) as anio, MONTH(fecha) as mes, SUM(horas) as horas')
                ->where('alumno_id', $alumnoId)
                ->whereYear('fecha', date('Y'))
                ->groupBy('anio', 'mes')
                ->orderByDesc('anio')
                ->orderByDesc('mes')
                ->get();

            if ($horasPorMes->isEmpty()) {
                return response()->json([
                    'success' => true,
                    'data' => []
                ]);
            }

            return response()->json([
                'success' => true,
                'data' => $horasPorMes
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al obtener las horas por mes: ' . $e->getMessage()
            ], 500);
        }
    }

    // Eliminar un plan de trabajo asignado a un alumno
    public function eliminarPlanTrabajo($alumnoId, $planId)
    {
        try {
            $alumno = Alumno::findOrFail($alumnoId);
            
            // Verificar si el plan está asignado al alumno
            if (!$alumno->planesTrabajo()->where('plan_trabajo_id', $planId)->exists()) {
                return response()->json([
                    'success' => false,
                    'message' => 'El plan de trabajo no está asignado al alumno'
                ], 404);
            }
            
            // Verificar si hay horas registradas para este plan
            $horasRegistradas = $alumno->horasTrabajadas()
                ->where('plan_trabajo_id', $planId)
                ->exists();
                
            if ($horasRegistradas) {
                return response()->json([
                    'success' => false,
                    'message' => 'No se puede eliminar el plan porque tiene horas registradas'
                ], 422);
            }
            
            // Eliminar la asignación del plan
            $alumno->planesTrabajo()->detach($planId);
            
            return response()->json([
                'success' => true,
                'message' => 'Plan de trabajo eliminado exitosamente'
            ]);
            
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Error al eliminar el plan de trabajo: ' . $e->getMessage()
            ], 500);
        }
    }
}