<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

include_once '../../config/database.php';

$database = new Database();
$db = $database->getConnection();

$id = isset($_GET['id']) ? $_GET['id'] : die();

$query = "SELECT 
            id,
            title,
            description,
            deadline,
            priority,
            is_completed,
            has_reminder,
            created_at,
            updated_at
          FROM tasks
          WHERE id = ?
          LIMIT 1";

$stmt = $db->prepare($query);
$stmt->bindParam(1, $id);
$stmt->execute();

$row = $stmt->fetch(PDO::FETCH_ASSOC);

if ($row) {
    $task_item = array(
        "id" => $row['id'],
        "title" => $row['title'],
        "description" => $row['description'],
        "deadline" => $row['deadline'],
        "priority" => $row['priority'],
        "is_completed" => (bool)$row['is_completed'],
        "has_reminder" => (bool)$row['has_reminder'],
        "created_at" => $row['created_at'],
        "updated_at" => $row['updated_at']
    );

    http_response_code(200);
    echo json_encode([
        "success" => true,
        "data" => $task_item
    ]);
} else {
    http_response_code(404);
    echo json_encode([
        "success" => false,
        "message" => "Task not found."
    ]);
}
?>