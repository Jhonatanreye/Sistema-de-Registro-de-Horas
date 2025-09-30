<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Models\Alumno;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;

class UserController extends Controller
{
    /**
     * Obtener todos los usuarios
     * GET /api/users
     */
    public function index()
    {
        $users = User::with('alumno')->get();

        return response()->json(['success' => true, 'data' => $users]);
    }

    /**
     * Registrar nuevo usuario con alumno
     * POST /api/users
     */
    public function store(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users',
            'password' => 'required|min:8',
            'matricula' => 'required|string|unique:alumnos,matricula',
            'carrera' => 'required|string',
            'apellido_paterno' => 'required|string'
        ]);
    

        $user = User::create([
            'name' => $request->name,
            'email' => $request->email,
            'password' => Hash::make($request->password)
        ]);

        $alumno = Alumno::create([
            'matricula' => $request->matricula,
            'nombre' => $request->name,
            'apellido_paterno' => $request->apellido_paterno,
            'apellido_materno' => $request->apellido_materno ?? null,
            'carrera' => $request->carrera,
            'user_id' => $user->id
        ]);

        return response()->json(['success' => true, 'user' => $user, 'alumno' => $alumno], 201);
    }

    /**
     * Mostrar un usuario específico
     * GET /api/users/{id}
     */
    public function show($id)
    {
        $user = User::with('alumno')->find($id);
        if (!$user) return response()->json(['success' => false, 'message' => 'Usuario no encontrado'], 404);
        return response()->json(['success' => true, 'data' => $user]);
    }

    /**
     * Actualizar usuario
     * PUT/PATCH /api/users/{id}
     */
    public function update(Request $request, $id)
    {
        $user = User::find($id);
        if (!$user) return response()->json(['success' => false, 'message' => 'Usuario no encontrado'], 404);

        $request->validate([
            'name' => 'sometimes|string|max:255',
            'email' => ['sometimes', 'email', 'max:255', Rule::unique('users')->ignore($user->id)],
            'password' => 'sometimes|string|min:8'
        ]);

        $data = $request->only(['name', 'email']);
        if ($request->has('password')) $data['password'] = Hash::make($request->password);

        $user->update($data);
        return response()->json(['success' => true, 'message' => 'Usuario actualizado', 'data' => $user]);
    }

    /**
     * Eliminar usuario
     * DELETE /api/users/{id}
     */
    public function destroy($id)
    {
        $user = User::find($id);
        if (!$user) return response()->json(['success' => false, 'message' => 'Usuario no encontrado'], 404);
        $user->delete();
        return response()->json(['success' => true, 'message' => 'Usuario eliminado']);
    }

    /**
     * Iniciar sesión
     * POST /api/login
     */
    public function login(Request $request)
    {
        $request->validate(['email' => 'required|email', 'password' => 'required']);
        $user = User::where('email', $request->email)->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json(['success' => false, 'message' => 'Credenciales incorrectas'], 401);
        }

        // Generar token de autenticación
        $token = $user->createToken('auth_token')->plainTextToken;

        // Buscar el alumno relacionado a este usuario
        $alumno = Alumno::where('user_id', $user->id)->first();

        return response()->json([
            'success' => true, 
            'message' => 'Login exitoso', 
            'user' => $user,
            'alumno' => $alumno,
            'token' => $token
        ]);
    }
}
