<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\OtpCode;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;

class PasswordResetController extends Controller
{
    public function sendPasswordResetOtp(Request $request)
    {
        $request->validate([
            'phone' => ['required', 'string', 'max:10', 'exists:users,phone'],
        ]);

        $otpCode = (string) random_int(100000, 999999);

        if(OtpCode::where('phone', $request->phone)->where('purpose', 'reset_password'))
        {
            OtpCode::where('phone', $request->phone)
            ->where('purpose', 'reset_password')
            ->delete();
        }

        OtpCode::create([
            'phone'     => $request->phone,
            'purpose'   => 'reset_password',
            'coded'     => Hash::make($otpCode),
            'expires_at'=> now()->addMinutes(5),
        ]);

        Log::info("password reset otp for{$request->phone}: {$otpCode}");

        return response()->json([
            'message' => 'OTP code sent successfully',
            'debug_otp' => app()->environment('local') ? $otpCode : null,
        ]);
    }

    public function verifyOtp(Request $request)
    {
        $request->validate([
            'phone'  => ['required', 'string', 'exists:users,phone'],
            'otp_code'=> ['required', 'string', 'size:6'],
        ]);

        $this->checkValidOtp($request->phone, $request->otp_code);

        return response()->json([
            'message' => 'otp code is valid and did not expired',
        ]);
    }

    public function resetPassword(Request $request)
    {
        $request->validate([
            'phone' => ['required', 'string', 'exists:users,phone'],
            // 'otp_code' => ['required', 'string', 'size:6'],
            'password' => ['required', 'string', 'min:6', 'confirmed'],
        ]);

        // $otp = $this->findValidOtp($request->phone, $request->otp_code);

        $otp = OtpCode::where('phone', $request->phone)
                ->where('purpose', 'reset_password')
                ->where('verified', 1)
                ->where('expires_at', '>=', now())
                ->latest()
                ->first();

        $user = User::where('phone', $request->phone)->firstOrFail();

        $user->update(['password' => $request->password,]);

        $user->tokens()->delete();

        $otp->delete();

        return response()->json([
            'message' => 'password reset successfully',
        ]);
    }

    public function checkValidOtp(string $phone, string $otp_code): OtpCode
    {
        $otp = OtpCode::where('phone', $phone)
            ->where('purpose', 'reset_password')
            ->where('verified', 0)
            ->where('expires_at', '>=', now())
            ->latest()
            ->first();

        if (!$otp || !Hash::check($otp_code, $otp->coded)) {
            throw ValidationException::withMessages([
                'otp_code' => ['either the otp code is wrong or it has expired.'],
            ]);
        }

        if (OtpCode::where('phone', $phone)
            ->where('purpose', 'reset_password')
            ->where('verified', 0)
            ->where('expires_at', '>=', now()))
        {
            $otp->where('verified', 0)->update(['verified' => 1]);
        }

        return $otp;
    }
}
