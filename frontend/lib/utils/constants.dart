class ApiConstants {
  // Ganti dengan IP address komputer Anda jika test di device fisik
  // Untuk emulator Android: gunakan 10.0.2.2
  // Untuk emulator iOS: gunakan localhost
  // Untuk device fisik: gunakan IP address komputer (misal: 192.168.1.100)
  
  static const String baseUrl = 'http://localhost/task_manager_api/api';
  
  // Endpoints
  static const String tasksEndpoint = '$baseUrl/tasks';
  static const String createTask = '$tasksEndpoint/create.php';
  static const String readTasks = '$tasksEndpoint/read.php';
  static const String readSingleTask = '$tasksEndpoint/read_single.php';
  static const String updateTask = '$tasksEndpoint/update.php';
  static const String deleteTask = '$tasksEndpoint/delete.php';
  static const String testConnection = '$baseUrl/test_connection.php';
  
  // Timeout
  static const Duration timeoutDuration = Duration(seconds: 30);
}