<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;

class UserController extends Controller
{
    // Khusus admin: ambil daftar user dengan role helpdesk (untuk assign tiket)
    public function helpdeskList(Request $request)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Tidak memiliki akses'], 403);
        }

        $helpdesks = User::where('role', 'helpdesk')->get(['id', 'name', 'email']);

        return response()->json($helpdesks);
    }

    // Khusus admin: kelola semua user
    public function index(Request $request)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Tidak memiliki akses'], 403);
        }

        $users = User::select('id', 'name', 'email', 'role', 'is_active', 'created_at')
            ->orderBy('created_at', 'desc')
            ->get();

        return response()->json($users);
    }

    // Khusus admin: aktif/nonaktifkan user
    public function toggleActive(Request $request, User $user)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Tidak memiliki akses'], 403);
        }

        if ($user->id === $request->user()->id) {
            return response()->json(['message' => 'Tidak bisa menonaktifkan akun sendiri'], 422);
        }

        $user->update(['is_active' => !$user->is_active]);

        return response()->json([
            'message' => $user->is_active ? 'User diaktifkan' : 'User dinonaktifkan',
            'user' => $user,
        ]);
    }

    // Khusus admin: ubah role user
    public function updateRole(Request $request, User $user)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Tidak memiliki akses'], 403);
        }

        $request->validate([
            'role' => 'required|in:user,helpdesk,admin',
        ]);

        $user->update(['role' => $request->role]);

        return response()->json([
            'message' => 'Role user berhasil diubah',
            'user' => $user,
        ]);
    }
}
