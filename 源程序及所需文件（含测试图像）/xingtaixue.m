function picture = xingtaixue(picture_2)
threshold = 45;
se=strel('disk',1);
picture_7=imopen(picture_2,se);              %闭运算imclose
picture_3 = bwmorph(picture_7,'hbreak',inf); %对二值图像的形态学操作 移除H连通的像素
picture_4 = bwmorph(picture_3,'spur',inf);
picture_5 = bwmorph(picture_4,'open',inf);
picture_6 = bwareaopen(picture_5,threshold);
picture = ~picture_6;

%figure('NumberTitle','off','Name','形态学操作'),imshow(picture_6);title('形态学操作'); 