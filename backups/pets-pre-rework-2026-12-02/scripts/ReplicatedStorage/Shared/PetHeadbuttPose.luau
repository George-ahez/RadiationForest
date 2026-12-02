-- Shared position/tilt curve for the park's three gentle headbutts.
local Pose={}
function Pose.Frame(center,slot,elapsed,depthA,depthB)
 local sign=slot==1 and -1 or 1
 local contact=math.clamp((depthA+depthB)*.25+.08,1.15,2.3)
 local rest=contact+1.25
 local distance,bow,lift=rest,0,0
 if elapsed>=1 and elapsed<7 then
  local phase=(elapsed-1)%2
  if phase<.45 then local t=phase/.45;distance=rest+.3*t;bow=-.10*t
  elseif phase<.8 then local t=(phase-.45)/.35;t=t*t*(3-2*t);distance=rest+.3-(rest+.3-contact)*t;bow=.18*t
  elseif phase<1.15 then local t=(phase-.8)/.35;distance=contact+(rest+.25-contact)*math.sin(t*math.pi*.5);bow=.18-.27*t;lift=math.sin(t*math.pi)*.18
  else local t=(phase-1.15)/.85;distance=rest+.25*(1-t);bow=-.09*(1-t)end
 end
 local point=center+Vector3.new(sign*distance,lift,0)
 return CFrame.lookAt(point,Vector3.new(center.X,point.Y,center.Z))*CFrame.Angles(bow,0,0)
end
return Pose
