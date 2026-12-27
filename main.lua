function love.load()
  bg=love.graphics.newImage("sprites/background.png")
  scoreboard=love.graphics.newImage("sprites/scoreboard.png")
  scorefont=love.graphics.newFont("matrixtype.regular.ttf",28)
  defaultfont=love.graphics.getFont()

  bg:setFilter("nearest","nearest")
  scoreboard:setFilter("nearest","nearest")
  scorefont:setFilter("nearest","nearest")

  --constants
  width=1000
  height=600
  state="menu" --"menu", "serve", "rally", "point", "gameover"
  floortop=520
  player={x=0,y=0,w=0,h=0,vx=0,vy=0,team="left"}
  opp={x=0,y=0,w=0,h=0,vx=0,vy=0,team="right"}
  setter={x=0,y=0,w=0,h=0,team="left"}
  ops={x=0,y=0,w=0,h=0,team="right"}
  net={x=492,w=20,y=336,h=floortop-336}
  ball={x=0,y=0,r=10,scale=4,vx=0,vy=0}
  court={left=20,right=980}
  score={left=0,right=0}
  g=800
  aiserve=0
  charge=0
  touches=0
  lasthitter="left"
  side="left"
  server="left"
  c={left=1,right=-1}
  mx,my=love.mouse.getPosition()

  reset()
end


function love.keypressed(key)
  -- if key=="space" and player.y>=floortop -player.h then
  --   player.vy=-500
  -- end
  if key == "escape" then
    love.event.quit()
  end
end


-- function love.keyreleased(key)
--   if key=="space" then
--     bump()
--     spike()
--     charge=0
--   end
-- end

function love.mousereleased(x, y, button, istouch, presses)
  if button==1 then
    if state=="serve" then
      if server=="left" then
        serve(player,charge)
        charge=0
        state="rally"
      end
      return
    end
    bump(player,charge)
    spike(player,mx,my,charge)
    charge=0
  end
end


function reset()
  if server=="left" then
    ball.x=150
    ball.y=100
    ball.vx=150
    ball.vy=0
  else
    ball.x=width-150
    ball.y=100
    ball.vx=-150
    ball.vy=0
  end
  player.x=court.left
  player.w=40
  player.h=90
  player.y=floortop-player.h
  player.vx=0
  player.vy=0
  setter.w=40
  setter.x=net.x-setter.w-30
  setter.h=90
  setter.y=floortop-setter.h
  touches=0
  opp.w=40
  opp.x=court.right-opp.w
  opp.h=90
  opp.y=floortop-opp.h
  opp.vx=250
  opp.vy=0
  ops.x=net.x+net.w+30
  ops.w=40
  ops.h=90
  ops.y=floortop-ops.h
  state="serve"
  aiserve=0
end


function point()
  if (ball.x>=court.left and ball.x<=court.right) then
    if ball.x<= net.x +net.w/2 then
      -- print("Left")
      server="right"
      score.right=score.right+1
      reset()
    else
      -- print("Right")
      server="left"
      score.left=score.left+1
      reset()
    end
  else
    -- print("OUT")
  end
end


function inreach(b,player)
  local cx=math.max(player.x,math.min(ball.x,player.x+player.w))
  local cy=math.max(player.y,math.min(ball.y,player.y+player.h))
  local dx=cx-ball.x
  local dy=cy-ball.y
  local r=ball.r+b
  if dx*dx + dy*dy< r*r then
    return true
  else
    return false
  end
end


function nettouch()
  local cx=math.max(net.x,math.min(ball.x,net.x+net.w))
  local cy=math.max(net.y,math.min(ball.y,net.y+net.h))
  local dx=cx-ball.x
  local dy=cy-ball.y
  if dx*dx +dy*dy<ball.r*ball.r then
    if ball.y<net.y then
      ball.y=net.y-ball.r
      ball.vy=ball.vy*-0.4
    else
      if ball.x<= net.x +net.w/2 then
        ball.x=net.x-ball.r
      else
        ball.x=net.x + net.w +ball.r
      end
      ball.vx=ball.vx*-0.4
    end
  end
end


function serve(player,charge)
  ball.x=player.x+player.w/2
  ball.y=player.y-ball.r-10
  ball.vx=0
  ball.vy=-300+-400*charge
end


function bump(player,power)
  if inreach(25,player) and player.y+player.h>=floortop then
    touches=touches+1
    ball.vx=(50 + 200 * power)*c[player.team]
    ball.vy=(-200 + -400 *power)
    lasthitter=player.team
    if player.team=="right" then
      ball.vy=-600
      ball.vx=(ops.x + ops.w/2 -ball.x) /1.5
    end
  end
end


function spikevelocity(tx,ty,power)
  local dx=tx-ball.x
  local dy=ty-ball.y
  local length=math.sqrt(dx*dx + dy*dy)
  local speed=150 + 400*power
  local vx=dx/length *speed
  local vy=dy/length *speed
  if length > 0 then
    return vx,vy
  else
    return 0,0
  end
end


function spike(player,tx,ty,power)
  if inreach(25,player) and player.y+player.h<floortop then
    touches=touches+1
    ball.vx,ball.vy=spikevelocity(tx,ty,power)
    lasthitter=player.team
  end
end


function set(setter)
  local cx=math.max(setter.x,math.min(ball.x,setter.x+setter.w))
  local cy=math.max(setter.y,math.min(ball.y,setter.y+setter.h))
  local dx=cx-ball.x
  local dy=cy-ball.y
  if dx*dx + dy*dy < ball.r*ball.r and ball.vy >=0 then
    touches=touches+1
    ball.vy=-500
    ball.vx=-50*c[setter.team]
    lasthitter=setter.team
  end
end


function playerlimits(player)
  if player.x+player.w >= net.x and player.team== "left" then
    player.x=net.x-player.w
  end
  if player.x<=net.x+net.w and player.team=="right" then
    player.x=net.x+net.w
  end
  if player.x<=0 then
    player.x=0
  end
  if player.x+player.w>=width then
    player.x=width-player.w
  end
  if player.y+player.h>=floortop then
    player.vy=0
  end
end


function bounce()
  if ball.y+ball.r >=floortop then
    ball.vy=ball.vy*-0.75
    ball.y=floortop-ball.r
    point()
  end
end


function fault()
  if touches>3 or ball.x+ball.r<court.left or ball.x-ball.r>court.right then
    if lasthitter=="left" then
      score.right=score.right+1
      server="right"
    else
      score.left=score.left+1
      server="left"
    end
    reset()
    return true
  end
end


function landingx()
  local px,py=ball.x,ball.y
  local vx,vy=ball.vx,ball.vy
  local dt=0.03
  for i=1,300 do
    vy=vy+g*dt
    px=px+vx*dt
    py=py+vy*dt
    if py+ball.r>floortop then
      break
    end
  end
  return px
end


function clearnet(vx,vy)
  local px,py=ball.x,ball.y
  local dt=0.03
  for i=1,300 do
    vy=vy+g*dt
    px=px+vx*dt
    py=py+vy*dt
    if px>=net.x-ball.r and px<=net.x+net.w+ball.r and py + ball.r>=net.y then
      return false
    end
    if px< net.x-ball.r then
      return true
    end
  end
  return false
end


function oppai(dt)
  local target=landingx() - opp.w/2
  if touches>=2 then
    if opp.y+opp.h>=floortop and math.abs(target-opp.x) <=25 and ball.vy>0 and ball.y>100 then
      opp.vy=-500
    end
    if touches==2 and opp.y+opp.h<floortop then
      local aimy=floortop
      for i = 1 ,40 do
        local vx,vy=spikevelocity(250,aimy,1)
        if clearnet(vx,vy) then
          break
        end
        aimy=aimy-10
      end
      spike(opp,250,aimy,1)
    end
  end
  if landingx()+ball.r>=ops.x and landingx()-ball.r<=ops.x+ops.w then
    return
  end
  if landingx()>=net.x+net.w then
    if math.abs(target-opp.x)>5 then
      if target>opp.x then
        opp.x=opp.x+ opp.vx *dt
      else
        opp.x=opp.x- opp.vx*dt
      end
    end
    if math.abs(target-opp.x)<=25 and ball.vy>=0 and touches<2 then
      bump(opp,love.math.random())
    end
  end
end


function love.update(dt)
  if fault() then
    return
  end
  mx,my=love.mouse.getPosition()
  if love.keyboard.isDown("d") then
    player.x=player.x+250*dt
  end
  if love.keyboard.isDown("a") then
    player.x=player.x- 250*dt
  end
  if love.keyboard.isDown("space") and player.y+player.h >=floortop then
    player.vy=-500
  end
  if love.mouse.isDown(1) then
    charge=math.min(charge+dt,1)
  end
  player.vy=player.vy + g*dt
  opp.vy=opp.vy + g*dt
  opp.y=math.min(floortop-opp.h,opp.y+opp.vy*dt)
  player.y=math.min(floortop-player.h,player.y+player.vy*dt)
  if state=="serve" then
    if server=="right" then
      aiserve=aiserve+dt
      if aiserve>=1 then
        serve(opp,love.math.random())
        state="rally"
      end
    end
  else
    ball.vy=ball.vy+g*dt
    ball.y=ball.y+ball.vy*dt
    ball.x=ball.x+ball.vx*dt
  end
  if ball.x<= net.x +net.w/2 then
    -- print("Left")
    if side~="left" then
      touches=0
    end
    side="left"
  else
    -- print("Right")
    if side~="right" then
      touches=0
    end
    side="right"
  end
  -- if ball.x+ball.r <=0 or ball.x-ball.r>=width then
  --   -- print("Out")
  --   reset()
  -- end
  bounce()
  nettouch()
  playerlimits(player)
  playerlimits(opp)
  set(setter)
  set(ops)
  oppai(dt)
end


function love.draw()
  --world
  love.graphics.draw(bg,0,0,0,4,4)
  love.graphics.rectangle("line",net.x,net.y,net.w,net.h)

  --scoreboard
  love.graphics.draw(scoreboard,404,188,0,4,4)
  love.graphics.setFont(scorefont)
  love.graphics.setColor(1,1,1)
  love.graphics.printf(score.left,416,232,80,"center")
  love.graphics.printf(score.right,504,232,80,"center")

  --ball and players
  love.graphics.setFont(defaultfont)
  if state ~="serve" then  
    love.graphics.circle("fill",ball.x,ball.y,ball.r)
  end
  love.graphics.rectangle("line",player.x,player.y,player.w,player.h)
  love.graphics.rectangle("line",setter.x,setter.y,setter.w,setter.h)
  love.graphics.rectangle("line",opp.x,opp.y,opp.w,opp.h)
  love.graphics.rectangle("line",ops.x,ops.y,ops.w,ops.h)
  love.graphics.rectangle("fill",player.x-10,player.y-30,charge*60,10)
  love.graphics.circle("line", landingx(), floortop, 6)
  --predictive marker
  if player.y + player.h < floortop and inreach(50,player) and ball.x<=net.x +net.w/2 then
    local vx,vy = spikevelocity(mx,my,charge)
    local px,py = ball.x,ball.y
    local dt=0.03
    if inreach(25,player) then
      love.graphics.setColor(0,1,0)
    else
      love.graphics.setColor(1,0,0)
    end
    for i=1,30 do
      vy=vy+g*dt
      px=px+vx*dt
      py=py+vy*dt
      love.graphics.circle("fill", px, py, 2)
      if py+ball.r > floortop then
        break
      end
    end
  end
  love.graphics.setColor(1,1,1)
end
