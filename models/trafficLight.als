module trafficLight

open util/ordering[Time]

abstract sig Color {}
one sig Red, Green, Yellow extends Color {}

sig Time {
  light: one Color
}

fact initialState {
  first.light = Red
}

fact transition {
  all t: Time - last |
    let t2 = t.next |
      (t.light = Red    => t2.light = Green) and
      (t.light = Green  => t2.light = Yellow) and
      (t.light = Yellow => t2.light = Red)
}

assert noInvalidColor {
  all t: Time |
    t.light in Red + Green + Yellow
}

assert allTimeChangeColor {
    all t: Time - last |
        let t2 = t.next |
        t.light != t2.light
}

assert notLightUp2Colors {
    all t: Time |
        t.light = Red 
          => t.light != Green and t.light != Yellow
          else t.light = Green 
                 => t.light != Red and t.light != Yellow
                 else t.light != Red and t.light != Green
}

assert allTimeRedAfeteRed {
    all t: Time - last |
        let t2 = t.next |
        t.light = Red => t2.light = Red
}

check noInvalidColor for 6
check allTimeChangeColor for 6
check notLightUp2Colors for 6
check allTimeRedAfeteRed for 6
run {} for 6
