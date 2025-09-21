import 'dart:io';
import 'dart:math';

void main() {
  print('=== Крестики-нолики ===');
  playGame();
}

void playGame() {
  // Выбор режима игры
  print('\nВыберите режим:');
  print('1. Игрок vs Игрок');
  print('2. Игрок vs Робот');
  String? mode = stdin.readLineSync();
  bool vsRobot = mode == '2';

  // Выбор размера поля
  int size = 3;
  while (true) {
    print('\nВведите размер поля (3-9):');
    try {
      size = int.parse(stdin.readLineSync()!);
      if (size >= 3 && size <= 9) break;
      print('Некорректный размер! Попробуйте ещё раз.');
    } catch (e) {
      print('Ошибка ввода! Введите число.');
    }
  }

  // Инициализация игры
  bool isXturn = Random().nextBool(); // Случайный выбор первого игрока
  List<List<String>> board = List.generate(size, (_) => List.filled(size, '.'));
  bool winner = false;
  int moveCount = 0;
  String currentPlayer = isXturn ? 'X' : '0';

  print('\n${currentPlayer} ходит первым!');

  // Основной игровой цикл
  while (!winner && moveCount < size * size) {
    print('\nТекущее состояние поля:');
    generateBoard(board);

    if (isXturn || !vsRobot) {
      playerMove(board, currentPlayer);
    } else {
      robotMove(board, '0'); // Робот всегда играет за '0'
    }

    winner = checkWinner(board, currentPlayer);
    if (!winner) {
      isXturn = !isXturn;
      currentPlayer = isXturn ? 'X' : '0';
      moveCount++;
    }
  }

  // Результат игры
  print('\nТекущее состояние поля:');
  generateBoard(board);
  if (winner) {
    print('${currentPlayer} выиграл!');
  } else {
    print('Ничья!');
  }

  // Перезапуск игры
  print('\nХотите сыграть ещё раз? (y/n)');
  if (stdin.readLineSync() == 'y') {
    playGame();
  } else {
    print('Игра завершена. До свидания!');
  }
}

// Ход игрока
void playerMove(List<List<String>> board, String player) {
  while (true) {
    print('\n$player, введите строку и столбец (например, "1 2"):');
    try {
      String? input = stdin.readLineSync();
      List<String> coordinates = input!.split(' ');
      if (coordinates.length != 2) throw FormatException('Некорректный ввод!');

      int row = int.parse(coordinates[0]) - 1;
      int col = int.parse(coordinates[1]) - 1;

      if (row < 0 || row >= board.length || col < 0 || col >= board.length) {
        print('Координаты вне поля! Попробуйте ещё раз.');
        continue;
      }

      if (board[row][col] != '.') {
        print('Клетка уже занята! Попробуйте ещё раз.');
        continue;
      }

      board[row][col] = player;
      break;
    } catch (e) {
      print('Ошибка ввода! Введите два числа через пробел.');
    }
  }
}

// Ход робота (простейший ИИ)
void robotMove(List<List<String>> board, String robot) {
  print('\nХод робота:');
  Random random = Random();

  // Поиск свободной клетки
  for (int i = 0; i < board.length; i++) {
    for (int j = 0; j < board.length; j++) {
      if (board[i][j] == '.') {
        // Проверка на выигрышный ход для робота
        board[i][j] = robot;
        if (checkWinner(board, robot)) {
          print('Робот поставил $robot в (${i + 1}, ${j + 1})');
          return;
        }
        board[i][j] = '.';

        // Проверка на блокировку выигрыша игрока
        board[i][j] = 'X';
        if (checkWinner(board, 'X')) {
          board[i][j] = robot;
          print('Робот поставил $robot в (${i + 1}, ${j + 1})');
          return;
        }
        board[i][j] = '.';
      }
    }
  }

  // Если нет выигрышных ходов, выбираем случайную клетку
  while (true) {
    int row = random.nextInt(board.length);
    int col = random.nextInt(board.length);
    if (board[row][col] == '.') {
      board[row][col] = robot;
      print('Робот поставил $robot в (${row + 1}, ${col + 1})');
      break;
    }
  }
}

// Проверка победителя
bool checkWinner(List<List<String>> board, String player) {
  int size = board.length;

  // Проверка строк
  for (int i = 0; i < size; i++) {
    bool rowWin = true;
    for (int j = 0; j < size; j++) {
      if (board[i][j] != player) {
        rowWin = false;
        break;
      }
    }
    if (rowWin) return true;
  }

  // Проверка столбцов
  for (int j = 0; j < size; j++) {
    bool colWin = true;
    for (int i = 0; i < size; i++) {
      if (board[i][j] != player) {
        colWin = false;
        break;
      }
    }
    if (colWin) return true;
  }

  // Проверка главной диагонали
  bool diag1Win = true;
  for (int i = 0; i < size; i++) {
    if (board[i][i] != player) {
      diag1Win = false;
      break;
    }
  }
  if (diag1Win) return true;

  // Проверка побочной диагонали
  bool diag2Win = true;
  for (int i = 0; i < size; i++) {
    if (board[i][size - 1 - i] != player) {
      diag2Win = false;
      break;
    }
  }
  if (diag2Win) return true;

  return false;
}

// Отображение поля
void generateBoard(List<List<String>> board) {
  int size = board.length;
  String horizontalLine = '  ' + ('---+' * size);
  horizontalLine = horizontalLine.substring(0, horizontalLine.length - 1);

  for (int i = 0; i < size; i++) {
    String row = '';
    for (int j = 0; j < size; j++) {
      row += ' ${board[i][j]} ';
      if (j < size - 1) row += '|';
    }
    print(row);
    if (i < size - 1) print(horizontalLine);
  }
}
