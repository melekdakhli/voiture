<?php

namespace App\Http\Controllers;

use App\Models\User;

use Illuminate\Support\Facades\Hash;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Validator;
use Symfony\Component\HttpFoundation\Response;
use Tymon\JWTAuth\Facades\JWTAuth;




class AuthController extends Controller
{
  public function register(Request $request)
{
    $validator = Validator::make($request->all(), [
        'fname' => 'required|string|max:255',
        'lname' => 'required|string|max:255',
        'email' => 'required|string|email|unique:users,email',
        'cin' => 'required|string|unique:users,cin',
        'nbr_tel' => 'required|string',
        'password' => 'required|string',
        'cpassword' => 'required|string|same:password',
    ]);

    if ($validator->fails()) {
        return response()->json(['errors' => $validator->errors()], 422);
    }

    $user = User::create([
        'fname' => $request->fname,
        'lname' => $request->lname,
        'cin' => $request->cin,
        'nbr_tel' => $request->nbr_tel,
        'email' => $request->email,
        'status' => 'non', // par défaut
        'password' => bcrypt($request->password),
    ]);

    return response()->json([
        'message' => 'Utilisateur créé avec succès',
        'user' => $user,
    ], 201);
}
public function login(Request $request)
{
    $credentials = $request->only('email', 'password');

    // Tente l'auth avec le guard 'api'
    if (!Auth::guard('api')->attempt($credentials)) {
        return response([
            'message' => 'Invalid credentials!'
        ], Response::HTTP_UNAUTHORIZED);
    }

    // Récupère l'utilisateur authentifié avec le guard 'api'
    $user = Auth::guard('api')->user();

    if ($user->status !== 'oui') {
        return response([
            'message' => 'Your account is not active!'
        ], Response::HTTP_UNAUTHORIZED);
    }
     $accessToken = Auth::guard('api')->claims([
        'user_id' => $user->id,
        'user_fname' => $user->fname,
         'user_lname' => $user->lname,
         'email' => $user->email
    ])->attempt($credentials); 
    

    $refreshToken = JWTAuth::claims(['typ' => 'refresh'])->fromUser($user);

     

    return response()->json([
        'message' => 'Login successful!',
        'access_token' => $accessToken,
        'refresh_token' => $refreshToken
    ]);
}
    
    public function user()
    {
        return Auth::guard('api')->user();
    }


   
    public function refreshToken(Request $request)
{
    $currentToken = $request->token; // Assume the current token is passed somehow, adjust based on your setup
    try {
        // Assuming you have a way to validate the refresh token, then issue a new token
        if (true /* validate the refresh token */) {
            $newToken = auth()->refresh(true, true); // This would refresh the token. Customize based on your actual refresh logic.
            return response()->json(['access_token' => $newToken]);
        }
    } catch (\Tymon\JWTAuth\Exceptions\TokenInvalidException $e) {
        return response()->json(['error' => 'Token is invalid'], 401);
    }
    // Additional error handling as necessary
}
public function edit($id)
    {

        $user = User::findOrFail($id);
        return $user;
    }

public function update(Request $request, $id) {
    $user = User::findOrFail($id);
    $user->update($request->all());
    return response()->json($user);
}

public function update1(Request $request, $id) {
    $user = User::findOrFail($id);
    $user->update($request->all());
    Mail::to($user->email)->send(new newMail2($user->fname));
    return response()->json($user);

}
public function destroy($id)
{
    $User = User::findOrFail($id); // Ensure you are finding the user by ID
    $User->delete();

    // Return a response to indicate success
    return response()->json(['message' => 'User deleted successfully.']);
}

}
