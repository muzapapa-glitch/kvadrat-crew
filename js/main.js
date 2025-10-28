import Game from './game.js';

// Инициализация игры
const canvas = document.getElementById('gameCanvas');
const game = new Game(canvas);

// Запуск игры
game.start();
