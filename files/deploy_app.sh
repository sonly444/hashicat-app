#!/bin/bash
# Copyright (c) HashiCorp, Inc.

# Script to deploy a very simple web application.
# The web app has a customizable image and some text.

cat << EOM > /var/www/html/index.html
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>퇴근 러너 2.0</title>
  <style>
    body { margin: 0; overflow: hidden; background: #111; color: white; font-family: 'Noto Sans KR', sans-serif; }
    canvas { display: block; margin: 0 auto; background: #222; }
    #score { position: absolute; top: 10px; left: 10px; font-size: 20px; }
  </style>
</head>
<body>
  <div id="score">점수: 0</div>
  <canvas id="gameCanvas" width="400" height="1000"></canvas>

  <script>
    const canvas = document.getElementById('gameCanvas');
    const ctx = canvas.getContext('2d');

    let player = { x: 185, y: 950, width: 30, height: 30, color: 'deepskyblue', speed: 10 };
    let obstacles = [];
    let score = 0;
    let speedLevel = 1;
    let obstacleSpeed = 4;
    let keys = {};

    function spawnObstacle() {
      const x = Math.random() * (canvas.width - 30);
      obstacles.push({ x: x, y: 0, width: 30, height: 30, color: 'crimson' });
    }

    function update() {
      ctx.clearRect(0, 0, canvas.width, canvas.height);

      // Player movement
      if (keys['ArrowLeft'] && player.x > 0) player.x -= player.speed;
      if (keys['ArrowRight'] && player.x + player.width < canvas.width) player.x += player.speed;

      // Draw player
      ctx.fillStyle = player.color;
      ctx.fillRect(player.x, player.y, player.width, player.height);

      // Update obstacles
      for (let i = 0; i < obstacles.length; i++) {
        obstacles[i].y += obstacleSpeed;
        ctx.fillStyle = obstacles[i].color;
        ctx.fillRect(obstacles[i].x, obstacles[i].y, obstacles[i].width, obstacles[i].height);

        // Collision detection
        if (
          player.x < obstacles[i].x + obstacles[i].width &&
          player.x + player.width > obstacles[i].x &&
          player.y < obstacles[i].y + obstacles[i].height &&
          player.y + player.height > obstacles[i].y
        ) {
          alert("퇴근 실패! 당신의 점수는 " + score + "점입니다.");
          document.location.reload();
        }
      }

      // Remove off-screen obstacles
      obstacles = obstacles.filter(obs => obs.y < canvas.height);

      // Score and speed
      score++;
      document.getElementById('score').innerText = "점수: " + score;

      if (score % 10 === 0 && speedLevel < 10) {
        speedLevel++;
        obstacleSpeed += 1;
      }
    }

    // Key events
    document.addEventListener('keydown', e => keys[e.code] = true);
    document.addEventListener('keyup', e => keys[e.code] = false);

    // Game loop
    setInterval(update, 1000 / 60);
    setInterval(spawnObstacle, 1000);
  </script>
</body>
</html>
EOM

echo "Script complete."
