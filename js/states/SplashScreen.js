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
