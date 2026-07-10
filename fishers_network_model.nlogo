globals [
  sustainable?
  initial-fish
  stable-ticks
  stabilization-period
  carrying-capacity
  message-shown?
  ticks-when-achieved
  max-ticks
  sustainability-achieved?
  fish-pop-history
  pink-id
  yellow-id
]


breed [ fishers fisher ]
breed [ fishes a-fish ]


fishers-own [
  radius
  period-utility
  utility
  period-yield
  hypo-utility
  total-utility
  resistance
]

to setup
  clear-all

  set fish-pop-history []
  set sustainability-achieved? false
  set max-ticks 1000
  set initial-fish (number-of-fishers * fish-per-fisher)
  set carrying-capacity (2 * initial-fish)


  ask patches [ set pcolor blue ]


  ask n-of number-of-fishers patches [
    sprout 1 [
      set breed fishers
      set shape "boat 3"
      set color yellow
      set size 3
      set total-utility 0
      set radius 5
      set resistance random-float 1
      setxy random-xcor random-ycor
    ]
  ]

  set stable-ticks 0
  set stabilization-period 50


  setup-fish initial-fish


  ask fishers [
  let possible-neighbors other fishers
  let k min (list connections-per-fisher count possible-neighbors)
  create-links-with n-of k possible-neighbors [
    set color gray
  ]
]



  ask one-of fishers [
    set color pink
    set pink-id who
]
ask one-of fishers with [color = yellow] [
  set yellow-id who
]

  reset-ticks

end


to setup-fish [num-fish]
  create-fishes num-fish [
    set shape "fish"
    set color green
    set size 0.6
    setxy random-xcor random-ycor
  ]
end


to go

  set fish-pop-history lput (count fishes) fish-pop-history
  if length fish-pop-history > stabilization-period [
  set fish-pop-history butfirst fish-pop-history
  ]


  if ticks >= max-ticks [
    user-message (word "FAILED: No 50-tick sustainability period in " max-ticks " ticks.")
    stop
  ]
  check-sustainability


  ask fishers [
    fishers-fish
    setxy random-xcor random-ycor
  ]
  ask fishers with [color = pink] [
    ask link-neighbors with [color = yellow] [
      let self-util period-utility
      let avg-peer-util mean [period-utility] of link-neighbors
      if avg-peer-util > self-util [
        if resistance < influence-prob [
          set color pink
          set radius 2
        ]
      ]
    ]
  ]

  ask turtles with [color = yellow] [
    let pink-neighbors count link-neighbors with [color = pink]
    let deg count link-neighbors
    if deg > 0 [
      let p_i influence-prob * (pink-neighbors / deg)
      let avg-peer-util mean [period-utility] of link-neighbors
      let self-util period-utility
      if avg-peer-util > self-util [
        if resistance < p_i [
          set color pink
        ]
      ]
    ]
  ]

  respawn-fish

  set-current-plot "Agent Utility Comparison"
set-current-plot-pen "Pink Agent"
plot [period-utility] of turtle pink-id
set-current-plot-pen "Yellow Agent"
plot [period-utility] of turtle yellow-id
  tick
end

to fishers-fish
  let fish-in-radius (fishes in-radius radius)
  let fish-caught 0
  let current-utility 0
  set period-utility 0
  set period-yield 0
  set hypo-utility 0

  while [
    (count fish-in-radius > 0 ) and (hypo-utility >= 0)]
  [
      let dying-fish one-of fish-in-radius
      ask dying-fish [die]
      set fish-caught fish-caught + 1
      set current-utility (yield-per-fish * fish-caught - (fish-caught ^ x))
      set fish-in-radius (fishes in-radius radius)
      set hypo-utility (yield-per-fish * (fish-caught + 1) - ((fish-caught + 1) ^ x))
   ]

    set period-yield (period-yield + fish-caught)
    set period-utility (period-utility + current-utility)
end

to respawn-fish

  let current-fish count fishes
  if current-fish < carrying-capacity [
    let new-fish (fish-pop-growthrate * current-fish * (1 - (current-fish / carrying-capacity)))

    set new-fish round new-fish

    set new-fish max (list 1 new-fish)


    create-fishes new-fish [

      setxy random-xcor random-ycor
      set shape "fish"
      set color white
      set size 0.6
    ]
  ]

end

to check-sustainability
  if length fish-pop-history < stabilization-period [ stop ]

  let avg-fish mean fish-pop-history
  let sd-fish standard-deviation fish-pop-history
  let threshold (0.6 * initial-fish)

  if (not sustainability-achieved?) and
     (avg-fish >= threshold) and
  (sd-fish <= (0.06 * initial-fish)) [
    set ticks-when-achieved ticks
    set sustainability-achieved? true
    user-message (word "SUCCESS! Sustainability achieved: avg = " round avg-fish
                   ", std dev = " precision sd-fish 2
                   " at tick " ticks)

  ]
  if not sustainability-achieved? [
    stop
  ]

end
@#$#@#$#@
GRAPHICS-WINDOW
203
10
706
514
-1
-1
15.0
1
10
1
1
1
0
0
0
1
-16
16
-16
16
0
0
1
ticks
30.0

BUTTON
47
47
113
80
NIL
setup\n
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
6
91
69
124
NIL
go 
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

SLIDER
7
196
179
229
number-of-fishers
number-of-fishers
0
20
5.0
1
1
NIL
HORIZONTAL

SLIDER
0
234
201
267
connections-per-fisher
connections-per-fisher
0
5
0.0
1
1
NIL
HORIZONTAL

SLIDER
0
389
172
422
x
x
0
5
5.0
0.1
1
NIL
HORIZONTAL

SLIDER
0
439
172
472
yield-per-fish
yield-per-fish
0
100
39.0
1
1
NIL
HORIZONTAL

SLIDER
0
485
185
518
fish-pop-growthrate
fish-pop-growthrate
0
1
0.35
0.01
1
NIL
HORIZONTAL

SLIDER
0
531
172
564
fish-per-fisher
fish-per-fisher
0
500
250.0
10
1
NIL
HORIZONTAL

MONITOR
731
15
820
60
NIL
count fishes
17
1
11

SLIDER
0
578
172
611
influence-prob
influence-prob
0
1
0.7
0.1
1
NIL
HORIZONTAL

PLOT
730
93
1059
257
Pink Fishers Share
Ticks
Fraction Pink 
0.0
1000.0
0.0
1.0
true
false
"" "set-current-plot \"Pink Fishers Share\"\nlet pink-count count fishers with [color = pink]\nlet total-count count fishers\nplot (pink-count / total-count)\n"
PENS
"default" 1.0 0 -2064490 true "" ""

BUTTON
90
92
153
125
NIL
go
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

PLOT
732
277
1060
508
Agent Utility Comparison
Ticks
Utility
0.0
10.0
0.0
15000.0
true
false
"set-current-plot \"Agent Utility Comparison\"\nset-current-plot-pen \"Pink Agent\"\nplot [period-utility] of turtle pink-id\nset-current-plot-pen \"Yellow Agent\"\nplot [period-utility] of turtle yellow-id" ""
PENS
"Pink Agent" 1.0 0 -3844592 true "" ""
"Yellow Agent" 1.0 0 -1184463 true "" ""

@#$#@#$#@
## WHAT IS IT?

(a general understanding of what the model is trying to show or explain)

## HOW IT WORKS

(what rules the agents use to create the overall behavior of the model)

## HOW TO USE IT

(how to use the model, including a description of each of the items in the Interface tab)

## THINGS TO NOTICE

(suggested things for the user to notice while running the model)

## THINGS TO TRY

(suggested things for the user to try to do (move sliders, switches, etc.) with the model)

## EXTENDING THE MODEL

(suggested things to add or change in the Code tab to make the model more complicated, detailed, accurate, etc.)

## NETLOGO FEATURES

(interesting or unusual features of NetLogo that the model uses, particularly in the Code tab; or where workarounds were needed for missing features)

## RELATED MODELS

(models in the NetLogo Models Library and elsewhere which are of related interest)

## CREDITS AND REFERENCES

(a reference to the model's URL on the web if it has one, as well as any other necessary credits, citations, and links)
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

boat 3
false
0
Polygon -1 true false 63 162 90 207 223 207 290 162
Rectangle -6459832 true false 150 32 157 162
Polygon -13345367 true false 150 34 131 49 145 47 147 48 149 49
Polygon -7500403 true true 158 37 172 45 188 59 202 79 217 109 220 130 218 147 204 156 158 156 161 142 170 123 170 102 169 88 165 62
Polygon -7500403 true true 149 66 142 78 139 96 141 111 146 139 148 147 110 147 113 131 118 106 126 71

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

sheep
false
15
Circle -1 true true 203 65 88
Circle -1 true true 70 65 162
Circle -1 true true 150 105 120
Polygon -7500403 true false 218 120 240 165 255 165 278 120
Circle -7500403 true false 214 72 67
Rectangle -1 true true 164 223 179 298
Polygon -1 true true 45 285 30 285 30 240 15 195 45 210
Circle -1 true true 3 83 150
Rectangle -1 true true 65 221 80 296
Polygon -1 true true 195 285 210 285 210 240 240 210 195 210
Polygon -7500403 true false 276 85 285 105 302 99 294 83
Polygon -7500403 true false 219 85 210 105 193 99 201 83

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

wolf
false
0
Polygon -16777216 true false 253 133 245 131 245 133
Polygon -7500403 true true 2 194 13 197 30 191 38 193 38 205 20 226 20 257 27 265 38 266 40 260 31 253 31 230 60 206 68 198 75 209 66 228 65 243 82 261 84 268 100 267 103 261 77 239 79 231 100 207 98 196 119 201 143 202 160 195 166 210 172 213 173 238 167 251 160 248 154 265 169 264 178 247 186 240 198 260 200 271 217 271 219 262 207 258 195 230 192 198 210 184 227 164 242 144 259 145 284 151 277 141 293 140 299 134 297 127 273 119 270 105
Polygon -7500403 true true -1 195 14 180 36 166 40 153 53 140 82 131 134 133 159 126 188 115 227 108 236 102 238 98 268 86 269 92 281 87 269 103 269 113

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
<experiments>
  <experiment name="Fishers_Network" repetitions="25" sequentialRunOrder="false" runMetricsEveryStep="false">
    <setup>random-seed (random 1000000)
reset-ticks
setup</setup>
    <go>go</go>
    <timeLimit steps="1000"/>
    <exitCondition>sustainability-achieved? or ticks &gt;= max-ticks</exitCondition>
    <metric>number-of-fishers</metric>
    <metric>connections-per-fisher</metric>
    <metric>ifelse-value sustainability-achieved? [1] [0]</metric>
    <metric>ticks-when-achieved</metric>
    <runMetricsCondition>sustainability-achieved? or ticks &gt;= max-ticks</runMetricsCondition>
    <enumeratedValueSet variable="influence-prob">
      <value value="0.8"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="connections-per-fisher">
      <value value="1"/>
      <value value="2"/>
      <value value="3"/>
      <value value="4"/>
      <value value="5"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="number-of-fishers">
      <value value="5"/>
      <value value="10"/>
      <value value="15"/>
      <value value="20"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="x">
      <value value="1.4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="fish-pop-growthrate">
      <value value="0.4"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="yield-per-fish">
      <value value="40"/>
    </enumeratedValueSet>
    <enumeratedValueSet variable="fish-per-fisher">
      <value value="250"/>
    </enumeratedValueSet>
  </experiment>
</experiments>
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
