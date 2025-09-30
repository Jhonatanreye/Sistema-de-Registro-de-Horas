<?php

namespace App\Http\Controllers;

use App\Models\Departamento;
use App\Models\Alumno;
use Illuminate\Http\Request;

class DepartamentoController extends Controller
{
    // Obtener todos los departamentos
    public function index()
    {
        $departamentos = Departamento::all();
        return response()->json($departamentos);
    }

    // Crear un nuevo departamento
    public function store(Request $request)
    {
        $request->validate([
            'nombre' => 'required|unique:departamentos|max:255'
        ]);

        $departamento = Departamento::create($request->all());
        return response()->json($departamento, 201);
    }

    // Obtener un departamento específico
    public function show($id)
    {
        $departamento = Departamento::findOrFail($id);
        return response()->json($departamento);
    }

    // Actualizar un departamento
    public function update(Request $request, $id)
    {
        $departamento = Departamento::findOrFail($id);
        
        $request->validate([
            'nombre' => 'required|unique:departamentos,nombre,'.$departamento->id.'|max:255'
        ]);

        $departamento->update($request->all());
        return response()->json($departamento);
    }

    // Eliminar un departamento
    public function destroy($id)
    {
        $departamento = Departamento::findOrFail($id);
        
        // Verificar si tiene alumnos asociados
        if($departamento->alumnos()->exists()) {
            return response()->json([
                'message' => 'No se puede eliminar el departamento porque tiene alumnos asociados'
            ], 422);
        }
        
        $departamento->delete();
        return response()->json(null, 204);
    }
    
    // Asignar un departamento a un alumno
    public function asignarDepartamento(Request $request, $id)
    {
        $departamento = Departamento::findOrFail($id);
        
        $request->validate([
            'alumno_id' => 'required|exists:alumnos,id'
        ]);
        
        $alumno = Alumno::findOrFail($request->alumno_id);
        
        // Actualizar el departamento del alumno
        $alumno->departamento_id = $departamento->id;
        $alumno->save();
        
        return response()->json([
            'message' => 'Departamento asignado correctamente al alumno',
            'alumno' => $alumno
        ]);
    }
}