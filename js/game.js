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
