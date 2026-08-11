function [bw,angle_diff1,angle_diff3] =image_segmentation(I)  %图像分割区域(车牌定位)

numberplate_color = yanse_shibie(I);

% if  numberplate_color==4
%     %disp(numberplate_color);
%     Image=im2double(I); %双精度类型 便于运算
%     I = rgb2gray(I);%预处理灰度处理
%     figure('NumberTitle','off','Name','图像分割');imshow(I);title('车牌图像');
%     %edit2_aa=str2double(0.1);
%     I = edge(I, 'Sobel', 0.1, 'both');%预处理边缘检测
%     %edit3_aa=round(str2double(13));
%     SE = strel('rectangle',[13,1]);
%     I = imerode(I, SE);%车牌定位图像腐蚀
%     %edit4_aa=round(str2double(300));
%     se = strel('rectangle', [300, 300]);
%     I = imclose(I, se);     %使用闭运算进行平滑处理
%     %edit5_aa=double(str2double(2000)) ;
%     I = bwareaopen(I, 2000);%车牌定位移除对象
%     img7=I;
% 
%     [y, x, z] = size(img7);
%     img8 = double(img7);    % 转成双精度浮点型
% 
%     % 车牌的蓝色区域
%     % Y方向
%     blue_Y = zeros(y, 1);
%     for i = 1:y
%         for j = 1:x
%             if(img8(i, j) == 1) % 判断车牌位置区域
%                 blue_Y(i, 1) = blue_Y(i, 1) + 1;    % 像素点统计
%             end
%         end
%     end
% 
%     % 找到Y坐标的最小值
%     img_Y1 = 1;
%     while (blue_Y(img_Y1) < 5) && (img_Y1 < y)
%         img_Y1 = img_Y1 + 1;
%     end
% 
%     % 找到Y坐标的最大值
%     img_Y2 = y;
%     while (blue_Y(img_Y2) < 5) && (img_Y2 > img_Y1)
%         img_Y2 = img_Y2 - 1;
%     end
% 
%     % x方向
%     blue_X = zeros(1, x);
%     for j = 1:x
%         for i = 1:y
%             if(img8(i, j) == 1) % 判断车牌位置区域
%                 blue_X(1, j) = blue_X(1, j) + 1;
%             end
%         end
%     end
% 
%     % 找到x坐标的最小值
%     img_X1 = 1;
%     while (blue_X(1, img_X1) < 5) && (img_X1 < x)
%         img_X1 = img_X1 + 1;
%     end
% 
%     % 找到x坐标的最小值
%     img_X2 = x;
%     while (blue_X(1, img_X2) < 5) && (img_X2 > img_X1)
%         img_X2 = img_X2 - 1;
%     end
% 
%     % 对图像进行裁剪
%     Picture = Image(img_Y1:img_Y2, img_X1:img_X2, :);%图像裁剪
%     bw = Picture;
% else
    Image=im2double(I); %双精度类型 便于运算
    I=rgb2hsv(Image);       %RGB模型转换hsv模型
    [y,x,z]=size(I);        %%y x z 返回RGB彩色图像数据矩阵行 列 等
    Blue_y = zeros(y, 1);
    if numberplate_color == 1
        p=[0.56 0.71 0.4 1 0.3 1 0]; %蓝色车牌//色调、饱和度、亮度的下上限，各方向上颜色点数变量
    elseif numberplate_color == 3
        p=[0.13 0.40 0.17 1 0.18 0.8 0];  %绿OK
    elseif numberplate_color==4
        p=[0 1 1 1 0 0 0];  %白，，，4
    else
        p=[0.05 0.5 0.3 1 0.36 0.8 0];  %黄ok，，，2
    end
    for i = 1 : y
        for j = 1 : x
            hij = I(i, j, 1);
            sij = I(i, j, 2);
            vij = I(i, j, 3);
            if (hij>=p(1) && hij<=p(2)) &&( sij >=p(3)&& sij<=p(4))&& (vij>=p(5)&&vij<=p(6))
                Blue_y(i, 1) = Blue_y(i, 1) + 1;  %蓝色象素点统计
            end
        end
    end

    [~, MaxY] = max(Blue_y);  %最大值
    Th = p(7);
    PY1 = MaxY;
    while ((Blue_y(PY1,1)>Th) && (PY1>1))
        PY1 = PY1 - 1;
    end
    PY2 = MaxY;
    while ((Blue_y(PY2,1)>Th) && (PY2<y))
        PY2 = PY2 + 1;
    end
    PY1 = PY1 - 2;
    PY2 = PY2 + 2;
    if PY1 < 1
        PY1 = 1;
    end
    if PY2 > y
        PY2 = y;
    end
    bw=Image(PY1:PY2,:,:);
    IY = I(PY1:PY2, :, :);
    I2=im2bw(IY,0.5);

    [y1,x1,z1]=size(IY);
    Blue_x=zeros(1,x1);
    for j = 1 : x1
        for i = 1 : y1
            hij = IY(i, j, 1);
            sij = IY(i, j, 2);
            vij = IY(i, j, 3);
            if (hij>=p(1) && hij<=p(2)) &&( sij >=p(3)&& sij<=p(4))&&...
                    (vij>=p(5)&&vij<=p(6))
                Blue_x(1, j) = Blue_x(1, j) + 1;
                %              bw1(i, j) = 1;
            end
        end
    end
    PY1;PY2;

    [~, MaxX] = max(Blue_x);
    Th = p(7);
    PX1 = MaxX;

    while ((Blue_x(1,PX1)>Th) && (PX1>1))
        PX1 = PX1 - 1;
    end
    PX2 = MaxX;
    while ((Blue_x(1,PX2)>Th) && (PX2<x1))
        PX2 = PX2 + 1;
    end
    PX3 = MaxX;
    while ((Blue_x(1,PX3)>Th) && (PX3<x1)) && (PY2 == MaxY)
        PX3 = PX3+1;
    end
    PX4 = MaxX;
    while ((Blue_x(1,PX4)>Th) && (PX4>1)) && (PY1 == MaxY)
        PX4 = PX4-1;
    end

    Picture=Image(PY1:PY2,PX1:PX2,:);
    bw = Picture;
    %figure('NumberTitle','off','Name','图像分割');imshow(bw);title('车牌图像');
    %=========计算夹角，用来判断是否需要错切============
    A=[PX1,PY1];
    B=[PX3,PY1];
    C=[PX2,PY2];
    D=[PX4,PY2];
    S_AB=B-A;%向量
    S_BC=B-C;%向量
    dotProduct1=dot(S_AB,S_BC);%计算点乘
    normAB=norm(S_AB);%计算向量的模长
    normBC=norm(S_BC);
    angle_diff0=acos(dotProduct1/(normAB*normBC));%如果两个向量都是实数，计算夹角（弧度）
    angle_diff1=rad2deg(angle_diff0);%弧度转换成度数

    S_AD=D-A;%向量
    S_DC=D-C;%向量
    dotProduct2=dot(S_AD,S_DC);%计算点乘
    normAD=norm(S_AD);%计算向量的模长
    normDC=norm(S_DC);
    angle_diff2=acos(dotProduct2/(normAD*normDC));%如果两个向量都是实数，计算夹角（弧度）
    angle_diff3=rad2deg(angle_diff2);%弧度转换成度数
    %figure('NumberTitle','off','Name','图像分割');imshow(bw);title('车牌图像');
% end

