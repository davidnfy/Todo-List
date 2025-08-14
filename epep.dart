import 'dart:io';

class Task {
  int id;
  String title;
  bool isCompleted;
  DateTime? dueDate;

  Task({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.dueDate,
  });
}

List<Task> tasks = [];
int nextId = 1;

void clearScreen() =>
    print(Process.runSync("clear", [], runInShell: true).stdout);

void showHeader(String title) {
  print('\n' + '=' * 50);
  print(title.toUpperCase().padLeft(30 + title.length ~/ 2));
  print('=' * 50);
}

void pressEnterToContinue() {
  print('\nTekan Enter untuk melanjutkan...');
  stdin.readLineSync();
}

void addTask() {
  clearScreen();
  showHeader('Tambah Tugas Baru');

  stdout.write('Judul tugas: ');
  final title = stdin.readLineSync()?.trim() ?? '';

  if (title.isEmpty) {
    print('Judul tidak boleh kosong!');
    pressEnterToContinue();
    return;
  }

  tasks.add(Task(id: nextId++, title: title));
  print('\n✅ Tugas "$title" berhasil ditambahkan!');
  pressEnterToContinue();
}

void viewTasks({bool showCompleted = false}) {
  clearScreen();
  showHeader('Daftar Tugas ${showCompleted ? '' : 'Aktif'}');
  
  final filteredTasks = tasks.where(
    (task) => showCompleted ? task.isCompleted : !task.isCompleted
  ).toList();
  
  if (filteredTasks.isEmpty) {
    print('Tidak ada tugas ${showCompleted ? 'selesai' : 'aktif'}');
    pressEnterToContinue();
    return;
  }
  
  for (final task in filteredTasks) {
    final status = task.isCompleted ? '[✔]' : '[ ]';
    final dueDate = task.dueDate != null 
      ? ' (${task.dueDate!.day}/${task.dueDate!.month})' 
      : '';
    print('${task.id}. $status ${task.title}$dueDate');
  }
  
  pressEnterToContinue();
}

void completeTask() {
  viewTasks(showCompleted: false);
  
  if (tasks.where((task) => !task.isCompleted).isEmpty) return;
  
  stdout.write('\nMasukkan ID tugas yang selesai: ');
  final input = stdin.readLineSync();
  
  try {
    final id = int.parse(input!);
    final task = tasks.firstWhere((task) => task.id == id);
    
    if (task.isCompleted) {
      print('Tugas sudah ditandai selesai sebelumnya!');
    } else {
      task.isCompleted = true;
      print('✅ Tugas "${task.title}" ditandai selesai!');
    }
  } catch (e) {
    print('ID tidak valid!');
  }
  
  pressEnterToContinue();
}

void deleteTask() {
  viewTasks(showCompleted: true);
  
  if (tasks.isEmpty) return;
  
  stdout.write('\nMasukkan ID tugas yang dihapus: ');
  final input = stdin.readLineSync();
  
  try {
    final id = int.parse(input!);
    final task = tasks.firstWhere((task) => task.id == id);
    tasks.removeWhere((task) => task.id == id);
    print('🗑 Tugas "${task.title}" dihapus!');
  } catch (e) {
    print('ID tidak valid!');
  }
  
  pressEnterToContinue();
}

void mainMenu() {
  while (true) {
    clearScreen();
    showHeader('aplikasi todo list cli');
    
    print('''
1. Tambah Tugas Baru
2. Lihat Tugas Aktif
3. Lihat Tugas Selesai
4. Tandai Tugas Selesai
5. Hapus Tugas
6. Keluar
    ''');
    
    stdout.write('Pilih menu (1-6): ');
    final choice = stdin.readLineSync();
    
    switch (choice) {
      case '1': addTask(); break;
      case '2': viewTasks(); break;
      case '3': viewTasks(showCompleted: true); break;
      case '4': completeTask(); break;
      case '5': deleteTask(); break;
      case '6': exit(0);
      default:
        print('Pilihan tidak valid!');
        pressEnterToContinue();
    }
  }
}

void main() => mainMenu();