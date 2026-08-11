function bb =zifu_shibie(image)
liccode=char(['0':'9' 'A':'Z' '冀黑湘桂贵京粤苏渝豫鲁陕川']); %建立自动识别字符代码表 
len = size(image,2);
for ii=1:len
    tu = double(cell2mat(image{ii}));
    if ii==1                 %第一位汉字识别
        kmin=36;
        kmax=49;
    elseif ii==2             %第二位 A~Z 字母识别
        kmin=9;
        kmax=36;
    elseif ii>=3
        kmin=1;
        kmax=36; 
    end
     k = 1;
    for k1 = kmin:kmax
        k2 = k1-kmin+1;
        fname=strcat('字符模板\',liccode(k1),'.bmp');
        picture = imread(fname);
        bw(:,:,k2) = imresize(im2bw(picture,graythresh(rgb2gray(picture))),[110 55],'bilinear');
        [y,x,z]=size(tu);
        sum =0;
        for i=1:y
            for j=1:x
                if  tu(i,j)==bw(i,j,k2)%统计黑白
                    sum=sum+1;
                end
            end
        end
        baifenbi(1,k)=sum/(160*55);
        k = k+1;
    end
    chepai= find(baifenbi>=max(baifenbi));
    jj =kmin+chepai-1;
    bb(ii) =' ';
    bb(ii)  = liccode(jj);
end
% grade = bb;
% switch(grade)
%     case 'A' 
%         fprintf('Excellent!\n' );
%     case 'B' 
%         fprintf('Well done\n' );
%     case 'C' 
%         fprintf('Well done\n' );
%     case 'D'
%         fprintf('You passed\n' );
% 
%     case 'F' 
%         fprintf('Better try again\n' );
% 
%     otherwise
%         fprintf('Invalid grade\n' );
% end

%figure('NumberTitle','off','Name','车牌号码'),title (['识别车牌号码:', bb],'Color','r');