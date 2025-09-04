#!/bin/bash
# Copyright (c) HashiCorp, Inc.

# Script to deploy a very simple web application.
# The web app has a customizable image and some text.

cat << EOM > /var/www/html/index.html
<!DOCTYPE html>
<html>
<head>
  <title>퇴근 러너</title>
  <style>
    body { margin: 0; overflow: hidden; background: #222; color: white; font-family: sans-serif; }
    canvas { display: block; margin: 0 auto; background: #333; }
    #score { position: absolute; top: 10px; left: 10px; font-size: 20px; }
  </style>
</head>
<body>
  <div id="score">Score: 0</div>
  <canvas id="gameCanvas" width="800" height="400"></canvas>

  <script>
    const canvas = document.getElementById('gameCanvas');
    const ctx = canvas.getContext('2d');

    let player = { x: 50, y: 300, width: 30, height: 30, color: 'skyblue', vy: 0, gravity: 1 };
    let obstacles = [];
    let score = 0;
    let speedLevel = 1;
    let gameSpeed = 4;

    function spawnObstacle() {
      obstacles.push({ x: canvas.width, y: 300, width: 30, height: 30, color: 'tomato' });
    }

    function update() {
      ctx.clearRect(0, 0, canvas.width, canvas.height);

      // Player physics
      player.vy += player.gravity;
      player.y += player.vy;
      if (player.y > 300) {
        player.y = 300;
        player.vy = 0;
      }

      // Draw player
      ctx.fillStyle = player.color;
      ctx.fillRect(player.x, player.y, player.width, player.height);

      // Update obstacles
      for (let i = 0; i < obstacles.length; i++) {
        obstacles[i].x -= gameSpeed;
        ctx.fillStyle = obstacles[i].color;
        ctx.fillRect(obstacles[i].x, obstacles[i].y, obstacles[i].width, obstacles[i].height);

        // Collision detection
        if (
          player.x < obstacles[i].x + obstacles[i].width &&
          player.x + player.width > obstacles[i].x &&
          player.y < obstacles[i].y + obstacles[i].height &&
          player.y + player.height > obstacles[i].y
        ) {
          alert("퇴근 실패! 점수: " + score);
          document.location.reload();
        }
      }

      // Remove off-screen obstacles
      obstacles = obstacles.filter(obs => obs.x + obs.width > 0);

      // Score and speed
      score++;
      document.getElementById('score').innerText = "Score: " + score;

      if (score % 10 === 0 && speedLevel < 10) {
        speedLevel++;
        gameSpeed += 1;
      }
    }

    // Jump on spacebar
    document.addEventListener('keydown', e => {
      if (e.code === 'Space' && player.y >= 300) {
        player.vy = -15;
      }
    });

    // Game loop
    setInterval(update, 1000 / 60);
    setInterval(spawnObstacle, 1500);
  </script>
</body>
</html>

EOM

echo "Script complete."
