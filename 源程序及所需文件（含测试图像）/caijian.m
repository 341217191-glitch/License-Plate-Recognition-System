function bw = caijian(picture_6)
threshold =45;
picture_7=touying(picture_6);
picture_8=~picture_7;
picture_9 = bwareaopen(picture_8, threshold);
picture_10=~picture_9;
[y,x]=size(picture_10);%对长宽重新赋值%1为白色
bw = picture_10;
[y,x] = size(bw);
dd = fix(x/45);
ddd = fix(x/40);
dd = x - dd;
ww = fix(y/55);
www = fix(y/40);
ww = y - ww;
bw = bw(www:ww,ddd:dd);
%figure('NumberTitle','off','Name','边框去除'),imshow(bw),title('边框去除');  