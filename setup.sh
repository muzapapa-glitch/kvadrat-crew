#!/bin/bash

# Скрипт для создания структуры проекта Квадрат Crew

echo "🎮 Создание проекта Квадрат Crew..."

# Создаем структуру папок
mkdir -p css js/states

# Создаем index.html
cat > index.html << 'EOF'
<!DOCTYPE html>
<html lang="ru">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Квадрат Crew</title>
    <link rel="stylesheet" href="css/style.css">
    <link href="https://fonts.googleapis.com/css2?family=Press+Start+2P&display=swap" rel="stylesheet">
</head>
<body>
    <canvas id="gameCanvas"></canvas>
    
    <script type="module" src="js/main.js"></script>
</body>
</html>
EOF

# Создаем css/style.css
cat > css/style.css << 'EOF'
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    background: #000;
    display: flex;
    justify-content: center;
    align-items: center;
    min-height: 100vh;
    font-family: 'Press Start 2P', monospace;
    overflow: hidden;
}

#gameCanvas {
    border: 4px solid #333;
    background: #0a0a0a;
    image-rendering: pixelated;
    image-rendering: crisp-edges;
    max-width: 100vw;
    max-height: 100vh;
}

/* 8-bit стиль */
canvas {
    image-rendering: -moz-crisp-edges;
    image-rendering: -webkit-crisp-edges;
    image-rendering: pixelated;
}
EOF

# Создаем js/main.js
cat > js/main.js << 'EOF'
import Game from './game.js';

// Инициализация игры
const canvas = document.getElementById('gameCanvas');
const game = new Game(canvas);

// Запуск игры
game.start();
EOF

# Создаем js/game.js
cat > js/game.js << 'EOF'
import SplashScreen from './states/SplashScreen.js';

class Game {
    constructor(canvas) {
        this.canvas = canvas;
        this.ctx = canvas.getContext('2d');
        
        // Размеры canvas
        this.width = 800;
        this.height = 600;
        this.canvas.width = this.width;
        this.canvas.height = this.height;
        
        // Отключаем сглаживание для pixel-perfect рендера
        this.ctx.imageSmoothingEnabled = false;
        
        // Состояния игры
        this.currentState = null;
        this.states = {
            splash: new SplashScreen(this)
        };
        
        // Управление
        this.keys = {};
        this.mouse = { x: 0, y: 0, clicked: false };
        
        // Время
        this.lastTime = 0;
        
        this.setupInput();
    }
    
    setupInput() {
        // Клавиатура
        window.addEventListener('keydown', (e) => {
            this.keys[e.code] = true;
        });
        
        window.addEventListener('keyup', (e) => {
            this.keys[e.code] = false;
        });
        
        // Мышь
        this.canvas.addEventListener('mousemove', (e) => {
            const rect = this.canvas.getBoundingClientRect();
            this.mouse.x = e.clientX - rect.left;
            this.mouse.y = e.clientY - rect.top;
        });
        
        this.canvas.addEventListener('click', (e) => {
            this.mouse.clicked = true;
        });
    }
    
    setState(stateName) {
        this.currentState = this.states[stateName];
        if (this.currentState && this.currentState.enter) {
            this.currentState.enter();
        }
    }
    
    start() {
        this.setState('splash');
        this.lastTime = performance.now();
        this.gameLoop();
    }
    
    gameLoop = (currentTime) => {
        // Вычисляем deltaTime
        const deltaTime = currentTime - this.lastTime;
        this.lastTime = currentTime;
        
        // Обновление
        if (this.currentState && this.currentState.update) {
            this.currentState.update(deltaTime);
        }
        
        // Очистка canvas
        this.ctx.fillStyle = '#0a0a0a';
        this.ctx.fillRect(0, 0, this.width, this.height);
        
        // Рендеринг
        if (this.currentState && this.currentState.render) {
            this.currentState.render(this.ctx);
        }
        
        // Сброс клика мыши
        this.mouse.clicked = false;
        
        // Следующий кадр
        requestAnimationFrame(this.gameLoop);
    }
}

export default Game;
EOF

# Создаем js/states/SplashScreen.js
cat > js/states/SplashScreen.js << 'EOF'
class SplashScreen {
    constructor(game) {
        this.game = game;
        this.alpha = 0;
        this.timer = 0;
        this.duration = 3000; // 3 секунды
        this.phase = 'fadein'; // fadein -> hold -> fadeout
        this.particles = [];
        
        // Создаем пиксельные частицы для эффекта
        for (let i = 0; i < 50; i++) {
            this.particles.push({
                x: Math.random() * 800,
                y: Math.random() * 600,
                size: Math.random() * 3 + 1,
                speed: Math.random() * 0.5 + 0.1,
                opacity: Math.random()
            });
        }
    }
    
    enter() {
        this.alpha = 0;
        this.timer = 0;
        this.phase = 'fadein';
    }
    
    update(deltaTime) {
        this.timer += deltaTime;
        
        // Обновляем частицы
        this.particles.forEach(p => {
            p.opacity += p.speed * (deltaTime / 1000);
            if (p.opacity > 1) p.opacity = 0;
        });
        
        // Фазы анимации
        if (this.phase === 'fadein') {
            this.alpha = Math.min(1, this.timer / 1000);
            if (this.timer > 1000) {
                this.phase = 'hold';
                this.timer = 0;
            }
        } else if (this.phase === 'hold') {
            if (this.timer > 1500) {
                this.phase = 'fadeout';
                this.timer = 0;
            }
        } else if (this.phase === 'fadeout') {
            this.alpha = Math.max(0, 1 - this.timer / 1000);
            if (this.timer > 1000) {
                // Переход к следующему экрану (пока просто зацикливаем)
                this.enter();
            }
        }
        
        // Пропуск по Space или клику
        if (this.game.keys['Space'] || this.game.mouse.clicked) {
            this.phase = 'fadeout';
            this.timer = 999;
        }
    }
    
    render(ctx) {
        const centerX = this.game.width / 2;
        const centerY = this.game.height / 2;
        
        // Рисуем частицы фона
        this.particles.forEach(p => {
            ctx.fillStyle = `rgba(100, 200, 255, ${p.opacity * 0.3})`;
            ctx.fillRect(p.x, p.y, p.size, p.size);
        });
        
        // Настраиваем прозрачность
        ctx.globalAlpha = this.alpha;
        
        // Рисуем "Квадрат"
        ctx.font = '48px "Press Start 2P"';
        ctx.fillStyle = '#00ff00';
        ctx.textAlign = 'center';
        ctx.textBaseline = 'middle';
        
        // Небольшой glitch эффект в фазе hold
        let offsetX = 0;
        let offsetY = 0;
        if (this.phase === 'hold' && Math.random() > 0.95) {
            offsetX = (Math.random() - 0.5) * 4;
            offsetY = (Math.random() - 0.5) * 4;
        }
        
        ctx.fillText('КВАДРАТ', centerX + offsetX, centerY - 40 + offsetY);
        
        // Рисуем "Crew"
        ctx.font = '36px "Press Start 2P"';
        ctx.fillStyle = '#ffff00';
        ctx.fillText('CREW', centerX + offsetX, centerY + 30 + offsetY);
        
        // Квадратная рамка вокруг текста
        ctx.strokeStyle = '#00ffff';
        ctx.lineWidth = 3;
        ctx.strokeRect(centerX - 250, centerY - 80, 500, 140);
        
        // Углы рамки (8-bit style)
        const corners = [
            { x: centerX - 250, y: centerY - 80 },
            { x: centerX + 250, y: centerY - 80 },
            { x: centerX - 250, y: centerY + 60 },
            { x: centerX + 250, y: centerY + 60 }
        ];
        
        ctx.fillStyle = '#00ffff';
        corners.forEach(corner => {
            ctx.fillRect(corner.x - 5, corner.y - 5, 10, 10);
        });
        
        // Подсказка внизу
        if (this.phase === 'hold') {
            const hintAlpha = (Math.sin(this.timer / 200) + 1) / 2;
            ctx.globalAlpha = hintAlpha;
            ctx.font = '12px "Press Start 2P"';
            ctx.fillStyle = '#888';
            ctx.fillText('PRESS SPACE OR CLICK', centerX, this.game.height - 40);
        }
        
        // Сброс прозрачности
        ctx.globalAlpha = 1;
    }
}

export default SplashScreen;
EOF

# Создаем README.md
cat > README.md << 'EOF'
# 🎮 Квадрат Crew

8-битная стратегическая игра о создании съемочной команды.

## 🚀 Быстрый старт

### Запуск локально

**Python сервер (на MacBook):**
```bash
python3 -m http.server 8000
```

Откройте в браузере: `http://localhost:8000`

### Игра по локальной сети

1. Узнайте IP вашего компьютера:
   ```bash
   ifconfig | grep "inet "
   ```

2. На других устройствах откройте:
   ```
   http://192.168.X.X:8000
   ```

## 🎯 Текущий функционал

- ✅ Splash screen с анимацией "Квадрат Crew"
- ✅ 8-bit пиксельный стиль
- ✅ Система состояний игры

## 📝 Управление

- **Space / Click** - Пропустить заставку
EOF

# Создаем .gitignore
cat > .gitignore << 'EOF'
.DS_Store
node_modules/
*.log
EOF

echo "✅ Проект создан успешно!"
echo ""
echo "📁 Структура:"
echo "   index.html"
echo "   css/style.css"
echo "   js/main.js"
echo "   js/game.js"
echo "   js/states/SplashScreen.js"
echo "   README.md"
echo ""
echo "🚀 Запуск:"
echo "   python3 -m http.server 8000"
echo ""
echo "🌐 Откройте: http://localhost:8000"
echo ""
echo "📦 Git команды:"
echo "   git init"
echo "   git add ."
echo "   git commit -m 'Initial commit'"
echo "   git remote add origin https://github.com/muzapapa-glitch/kvadrat-crew.git"
echo "   git push -u origin main"
