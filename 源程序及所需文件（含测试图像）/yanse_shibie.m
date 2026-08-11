function numberplate_color = yanse_shibie(I)   % 车牌颜色识别
%UNTITLED2 此处显示有关此函数的摘要
% 分离RGB通道
r = I(:,:,1);
g = I(:,:,2);
b = I(:,:,3);

% 计算各通道的平均值
mean_r = mean(r(:));
disp(mean_r);
mean_g = mean(g(:));
disp(mean_g)
mean_b = mean(b(:));
disp(mean_b);

% 根据平均值进行颜色分类
if mean_b > mean_g && mean_b > mean_r
    numberplate_color=1;
    color='蓝色';
elseif mean_g > mean_b && mean_g > mean_r
    numberplate_color=3;
    color='绿色';
elseif mean_r > 170 && mean_g > 160 && mean_b > 160 
    numberplate_color=4;
    % disp(numberplate_color);
    % figure('NumberTitle','off','Name','图像分割');imshow(I);title('车牌图像');
    color='白色';
else
    numberplate_color=2;
    color='黄色';
    % disp('车牌颜色：黄色');
    % msgbox('车牌颜色：黄色','识别出的车牌颜色')
end






