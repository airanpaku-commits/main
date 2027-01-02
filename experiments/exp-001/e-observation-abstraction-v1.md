# E observation abstraction v1 — 2027-01-02

Question: does topology diversity translate to qualitative observation diversity at the actual UI strike frequency? Hypothesis: multiple matchings collapse to identical observations. Source freeze: b05c3f72b729f17d7c5025c5e39372ed4e3a26c0; spatial_room.gd, vibration_model.gd, vibration_experiment.gd and prior topology abstraction. Independent JS transcription, not Godot or participant execution. No tuning or R implementation. Run with Node after appending console.log(JSON.stringify(results)).

```js
// Source: b05c3f72b729f17d7c5025c5e39372ed4e3a26c0 spatial_room.gd, vibration_model.gd, vibration_experiment.gd.
// Independent JS transcription; not Godot execution. Missing observation is distinct from "none".
const nodes=[[1,100,.1],[.7,80,.12],[.7,80,.12],[1,100,.1],[1.4,45,.18]];
const states=["01,23","04,23","14,23","01,24","01,34","04,13","02,14","03,14","03,24","13,24","02,34","02,13"];
function observe(state){
 const edges=[...state.split(","),"12"].map(e=>[+e[0],+e[1]]);
 const a=[1,0,0,0,0],q=[[0,1,0]];
 for(let i=0;i<q.length;i++){
  const [u,v,h]=q[i];if(h>=8)continue;
  for(const [x,y] of edges){const t=x===u?y:y===u?x:-1;if(t<0)continue;
   const [m,k,d]=nodes[t],f=Math.sqrt(k/m)/(2*Math.PI);
   const c=v*.8/(1+d+4*((1.6-f)/f)**2);
   if(c<=1e-6||c<=a[t]+1e-6)continue;
   a[t]=c;q.push([t,c,h+1]);
  }
 }
 return a.map(v=>v===0?"absent":v<.01?"none":v<.02?"low":v<.04?"medium":"strong");
}
const results=states.map(s=>[s,observe(s)]);
console.log(JSON.stringify(results));
```

Observed in JS runtime:
```json
[
  [
    "01,23",
    [
      "strong",
      "strong",
      "strong",
      "strong",
      "absent"
    ]
  ],
  [
    "04,23",
    [
      "strong",
      "absent",
      "absent",
      "absent",
      "strong"
    ]
  ],
  [
    "14,23",
    [
      "strong",
      "absent",
      "absent",
      "absent",
      "absent"
    ]
  ],
  [
    "01,24",
    [
      "strong",
      "strong",
      "strong",
      "absent",
      "strong"
    ]
  ],
  [
    "01,34",
    [
      "strong",
      "strong",
      "strong",
      "absent",
      "absent"
    ]
  ],
  [
    "04,13",
    [
      "strong",
      "absent",
      "absent",
      "absent",
      "strong"
    ]
  ],
  [
    "02,14",
    [
      "strong",
      "strong",
      "strong",
      "absent",
      "strong"
    ]
  ],
  [
    "03,14",
    [
      "strong",
      "absent",
      "absent",
      "strong",
      "absent"
    ]
  ],
  [
    "03,24",
    [
      "strong",
      "absent",
      "absent",
      "strong",
      "absent"
    ]
  ],
  [
    "13,24",
    [
      "strong",
      "absent",
      "absent",
      "absent",
      "absent"
    ]
  ],
  [
    "02,34",
    [
      "strong",
      "strong",
      "strong",
      "absent",
      "absent"
    ]
  ],
  [
    "02,13",
    [
      "strong",
      "strong",
      "strong",
      "strong",
      "absent"
    ]
  ]
]
```

Distinct full port observation vectors: 6 / 12. Absent nodes are omitted by actual adapter, not reported as none. Port-level vectors are not necessarily distinguishable in UI (both cable ports share a label). No F comparison or held-out feasibility claim. Next: freeze matched F and case predicates, verify with actual Godot room; do not treat this transcription as native execution. No human data or paid service. Historical CI #528 unchanged, tested SHA 5c7532363548452f9f01c63bbe0281ce1716be62, 871/0 each version; no new CI evidence. Pre-write audit: issues and PRs empty, discussions disabled.
