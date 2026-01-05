<?php
header("Access-Control-Allow-Origin: *"); // Allow all origins (or specify http://localhost:18132 for testing)
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Authorization, Content-Type");

// Handle CORS preflight request
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200); // OK status for preflight
    exit; // Stop here—no need to process further
}

require '../vendor/autoload.php';
use \Firebase\JWT\JWT;

include_once '../config/database.php';

$db = new Database();
$conn = $db->getConnection();

$secret_key = "your_strong_secret_key_32chars!";
$issuer = "bus_attendance";
$expiration_time = time() + 3600; // 1 hour

$data = json_decode(file_get_contents("php://input"));

if (!empty($data->email) && !empty($data->password)) {
    $stmt = $conn->prepare("SELECT * FROM users WHERE email = :email");
    $stmt->bindParam(":email", $data->email);
    $stmt->execute();
    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($user && password_verify($data->password, $user['password'])) {
        $token = [
            "iss" => $issuer,
            "iat" => time(),
            "exp" => $expiration_time,
            "data" => [
                "id" => $user['id'],
                "email" => $user['email'],
                "role" => $user['role'],
                "route_id" => $user['route_id']
            ]
        ];

        $jwt = JWT::encode($token, $secret_key, 'HS256');

        $stmt = $conn->prepare("UPDATE users SET last_login = NOW() WHERE id = :id");
        $stmt->bindParam(":id", $user['id']);
        $stmt->execute();

        http_response_code(200);
        echo json_encode([
            "message" => "Login successful",
            "jwt" => $jwt,
            "role" => $user['role'],
            "route_id" => $user['route_id']
        ]);
    } else {
        http_response_code(401);
        echo json_encode(["message" => "Invalid credentials"]);
    }
} else {
    http_response_code(400);
    echo json_encode(["message" => "Incomplete data"]);
}
?>