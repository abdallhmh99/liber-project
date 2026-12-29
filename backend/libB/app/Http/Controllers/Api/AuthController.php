<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
        public function register(Request $request)
    {
        $validated = $request->validate([
            'name'                 => ['required', 'string', 'max:255'],
            'phone'                => ['required', 'string', 'max:10', 'unique:users,phone'],
            'password'             => ['required', 'string', 'min:6'],
            'role'                 => ['sometimes', 'in:borrower,admin'],
            'borrower_home_address'=> ['nullable', 'string', 'max:255'],
            // 'payment_info'         => ['nullable', 'string', 'max:255'],
            // 'locale'                 => ['sometimes', 'in:en,ar'],
        ]);

        $user = User::create([
            'name'                  => $validated['name'],
            'phone'                 => $validated['phone'],
            'password'              => $validated['password'],
            'role'                  => $validated['role'] ?? 'borrower',
            'borrower_home_address' => $validated['borrower_home_address'] ?? null,
            // 'payment_info'          => $validated['payment_info'] ?? null,
            // 'locale'                  => $validated['locale'] ?? 'en',
        ]);

        $token = $user->createToken('mobile_app')->plainTextToken;

        return response()->json([
            'message' => 'registered successfully',
            'user'    => $user,
            'token'   => $token
        ], 201);
    }

    public function login(Request $request)
    {
        $request->validate([
            'phone'=> ['required', 'string'],
            'password'=> ['required', 'string'],
        ]);

        $user = User::where('phone', $request->phone)->first();

        if(!$user)
        {
            throw ValidationException::withMessages([
                'phone' => ['there is not any user with this phone number.'],
            ]);
        }
        else if(!Hash::check($request->password, $user->password))
        {
            throw ValidationException::withMessages([
                'password' => ['incorrect password.'],
            ]);
        }

        $token = $user->createToken('mobile_app')->plainTextToken;

        return response()->json([
            'message' => 'logged in successfully',
            'user'    => $user,
            'token'   => $token
        ], 200);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'logged out successfully',
        ], 200);
    }
}
