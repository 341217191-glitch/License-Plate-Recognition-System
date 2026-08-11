function fix_template_colors()
% fix_template_colors.m
% 功能：直接检测并修复所有模板的颜色不一致问题
%   确保所有模板都是：白字黑底（字符白色=1，背景黑色=0）
%   统一尺寸 40x20
%
% 使用方法：在 MATLAB 中运行 >> fix_template_colors

fprintf('========================================\n');
fprintf('  模板颜色修复工具\n');
fprintf('  目标：统一为白字黑底 (白色=字符=1, 黑色=背景=0)\n');
fprintf('========================================\n\n');

baseDir = fileparts(mfilename('fullpath'));
if isempty(baseDir)
    baseDir = pwd;
end

% 处理汉字库
hanziDir = fullfile(baseDir, '车牌汉字库');
fprintf('=== 汉字库: %s ===\n', hanziDir);
fix_directory_colors(hanziDir, 21);

% 处理字符库
charDir = fullfile(baseDir, '车牌字符库');
fprintf('\n=== 字符库: %s ===\n', charDir);
fix_directory_colors(charDir, 34);

fprintf('\n========================================\n');
fprintf('  修复完成！\n');
fprintf('========================================\n');
end

function fix_directory_colors(templateDir, expectedCount)
% 修复目录中所有模板的颜色

if ~exist(templateDir, 'dir')
    fprintf('  错误：目录 %s 不存在！\n', templateDir);
    return;
end

files = dir(fullfile(templateDir, '*.jpg'));
fprintf('  共找到 %d 个文件\n', length(files));

invertedCount = 0;
processedCount = 0;

for i = 1:length(files)
    fname = files(i).name;
    fpath = fullfile(templateDir, fname);

    try
        % 读取原始图片
        img = imread(fpath);

        % 转为灰度
        if size(img, 3) == 3
            img = rgb2gray(img);
        end

        % 统一尺寸
        if ~isequal(size(img), [40, 20])
            img = imresize(img, [40, 20], 'nearest');
        end

        % 转为二值图像
        try
            bw = imbinarize(img);
        catch
            level = graythresh(img);
            bw = im2bw(img, level);
        end

        % 计算白色像素占比
        whiteRatio = sum(bw(:)) / numel(bw);

        % 判断是否需要反转
        % 白字黑底：白色（字符）较少，约 15%-45%
        % 黑字白底：白色（背景）较多，约 55%-85%
        needInvert = false;
        if whiteRatio > 0.5
            needInvert = true;
        elseif whiteRatio < 0.05
            % 几乎全黑，可能是错误，但也尝试判断
            % 检查原图的实际像素值来确定
            avgPixel = mean(double(img(:)));
            if avgPixel > 128
                % 原图偏白，可能字符被阈值化成了黑色
                needInvert = true;
            end
        end

        if needInvert
            bw = ~bw;
            invertedCount = invertedCount + 1;
            fprintf('    [反转] %-10s  白像素 %.0f%% -> %.0f%% (黑字白底 → 白字黑底)\n', ...
                fname, whiteRatio*100, sum(bw(:))/numel(bw)*100);
        else
            fprintf('    [OK]   %-10s  白像素 %.0f%% (白字黑底，正确)\n', ...
                fname, whiteRatio*100);
        end

        % 确保 logical 类型
        bw = logical(bw);

        % 保存修复后的模板
        imwrite(bw, fpath, 'JPEG', 'Quality', 95);
        processedCount = processedCount + 1;

    catch e
        fprintf('    [错误] %s - %s\n', fname, e.message);
    end
end

fprintf('  处理完成: %d 个文件, %d 个被反转\n', processedCount, invertedCount);

% 最终验证
fprintf('\n  最终验证：\n');
allWhiteRatios = [];
inconsistentCount = 0;
for i = 1:length(files)
    fname = files(i).name;
    fpath = fullfile(templateDir, fname);
    try
        img = imread(fpath);
        if size(img, 3) == 3
            img = rgb2gray(img);
        end
        if islogical(img)
            wr = sum(img(:)) / numel(img);
        else
            wr = sum(img(:) > 128) / numel(img);
        end
        allWhiteRatios = [allWhiteRatios, wr];
        if wr > 0.5
            inconsistentCount = inconsistentCount + 1;
            fprintf('    ! 仍有问题: %s (白像素 %.0f%%)\n', fname, wr*100);
        end
    catch
    end
end

if ~isempty(allWhiteRatios)
    fprintf('  白像素范围: %.0f%% ~ %.0f%% (均值 %.0f%%)\n', ...
        min(allWhiteRatios)*100, max(allWhiteRatios)*100, mean(allWhiteRatios)*100);
end

if inconsistentCount == 0
    fprintf('  ✓ 所有模板颜色已统一为白字黑底！\n');
else
    fprintf('  ! 警告：仍有 %d 个模板颜色异常，请手动检查\n', inconsistentCount);
end
end
