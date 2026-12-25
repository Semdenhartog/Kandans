"""Eenmalig handwerk: schoenen die het uitsnijmodel miste in beeld 105, een streep wegdek in 103."""
import cv2,numpy as np,sys,shutil
D=sys.argv[1];f=lambda n:f'{D}/knip/{n:03d}.png'
m=cv2.imread(f(105),0);z=np.zeros_like(m)
for P in([(505,440),(590,440),(640,470),(665,530),(640,552),(560,575),(460,583),(400,570),(380,550),(440,530),(455,490)],[(430,-60),(560,-50),(622,0),(640,60),(695,160),(690,205),(655,230),(625,205),(560,130),(465,118)]):
    cv2.fillPoly(z,[np.array([(346+x/2,1152+y/2) for x,y in P]).round().astype(np.int32)],255,cv2.LINE_AA)
cv2.imwrite(f(105),np.maximum(m,cv2.GaussianBlur(z,(0,0),1.6)))
m=cv2.imread(f(103),0);m[1350:1420,:432]=0;cv2.imwrite(f(103),m)
