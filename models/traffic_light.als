module traffic_light

open util/ordering[Time]

abstract sig Color {}
one sig Red, Green, Yellow extends Color {}

sig Time {
  light: one Color
}

fact InitialState {
  first.light = Red
}

fact Transition {
  all t: Time - last |
    let t2 = t.next |
      (t.light = Red    => t2.light = Green) and
      (t.light = Green  => t2.light = Yellow) and
      (t.light = Yellow => t2.light = Red)
}

assert NoInvalidColor {
  all t: Time |
    t.light in Red + Green + Yellow
}

assert AllTimeChangeColor {
    all t: Time - last |
        let t2 = t.next |
        t.light != t2.light
}

assert NotLightUp2Colors {
    all t: Time |
        t.light = Red 
          => t.light != Green and t.light != Yellow
          else t.light = Green 
                 => t.light != Red and t.light != Yellow
                 else t.light != Red and t.light != Green
}

check NoInvalidColor for 6 expect 0
check AllTimeChangeColor for 6 expect 0
check NotLightUp2Colors for 6 expect 0
run {} for 6 expect 1
