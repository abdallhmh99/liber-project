<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\OtpCode;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;
use Illuminate\Support\Facades\Log;

$phoneNumber = 0;
class AuthController extends Controller
{

    public function sendRegisterOtp(Request $request)
    {
        $request->validate([
            'phone' => ['required', 'string', 'max:10'],
        ]);

        $otpCode = (string) random_int(100000, 999999);

        if(OtpCode::where('phone', $request->phone)->where('purpose', 'register'))
        {
            OtpCode::where('phone', $request->phone)
            ->where('purpose', 'register')
            ->delete();
        }

        OtpCode::create([
            'phone'     => $request->phone,
            'purpose'   => 'register',
            'coded'     => Hash::make($otpCode),
            'expires_at'=> now()->addMinutes(5),
        ]);

        Log::info("register otp for{$request->phone}: {$otpCode}");

        return response()->json([
            'message' => 'OTP code sent successfully',
            'debug_otp' => app()->environment('local') ? $otpCode : null,
        ]);
    }

    public function register(Request $request)
    {
        $validated = $request->validate([
            'name'                 => ['required', 'string', 'max:255'],
            'phone'                => ['required', 'string', 'max:10', 'unique:users,phone'],
            'password'             => ['required', 'string', 'min:6'],
            'borrower_home_address'=> ['nullable', 'string', 'max:255'],
            'payment_info'         => ['nullable', 'string', 'max:255'],
            'locale'               => ['sometimes', 'in:en,ar'],
            // 'otp_code'             => ['required', 'string', 'size:6'],
        ]);

        $otp = $this->getVerifiedOtp($validated['phone']);

        $user = User::create([
            'name'                  => $validated['name'],
            'phone'                 => $validated['phone'],
            'password'              => $validated['password'],
            'role'                  => 'borrower',
            'borrower_home_address' => $validated['borrower_home_address'] ?? null,
            'payment_info'          => $validated['payment_info'] ?? null,
            'locale'                => $validated['locale'] ?? 'en',
            'phone_verified_at'     => now(),
        ]);

        $token = $user->createToken('mobile_app')->plainTextToken;

        $otp->delete();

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

        if(!$user || !Hash::check($request->password, $user->password))
        {
            throw ValidationException::withMessages([
                'phone' => ['either phone number or password is wrong.'],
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

    public function verifyOtp(Request $request)
    {
        $request->validate([
            'phone'  => ['required', 'string', 'max:10'],
            'otp_code'=> ['required', 'string', 'size:6'],
        ]);

        $otp = $this->checkValidOtp($request->phone, $request->otp_code);

        $otp->where('id', $otp->id)->update(['verified' => 1]);

        return response()->json([
            'message' => 'otp code is valid and did not expired and has been verified successfully',
        ]);
    }

    private function checkValidOtp(string $phone, string $otp_code): OtpCode
    {
        $otp = OtpCode::where('phone', $phone)
            ->where('purpose', 'register')
            ->where('verified', 0)
            ->where('expires_at', '>=', now())
            ->latest()
            ->first();

        if (!$otp || !Hash::check($otp_code, $otp->coded)) {
            throw ValidationException::withMessages([
                'otp_code' => ['either the otp code is wrong or it has expired.'],
            ]);
        }

        return $otp;
    }

    private function getVerifiedOtp(string $phone): ?OtpCode
    {
        return OtpCode::where('phone', $phone)
            ->where('purpose', 'register')
            ->where('verified', 1)
            ->where('expires_at', '>=', now())
            ->latest()
            ->first();
    }
}
