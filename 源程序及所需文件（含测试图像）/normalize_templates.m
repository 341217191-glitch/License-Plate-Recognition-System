function normalize_templates()
% normalize_templates.m
% 功能：规范化车牌汉字库和字符库的所有模板
%   - 删除重复的 *(1).jpg 文件
%   - 统一为白字黑底 (白色=字符笔画=1, 黑色=背景=0)
%   - 统一尺寸为 40x20
%   - 保存为真正的 JPG 格式
%
% 使用方法：在 MATLAB 中运行 >> normalize_templates

fprintf('========================================\n');
fprintf('  车牌模板库规范化工具\n');
fprintf('========================================\n\n');

baseDir = fileparts(mfilename('fullpath'));
if isempty(baseDir)
    baseDir = pwd;
end

% ========== 处理汉字库 ==========
hanziDir = fullfile(baseDir, '车牌汉字库');
fprintf('[1/2] 处理汉字库: %s\n', hanziDir);

if ~exist(hanziDir, 'dir')
    fprintf('  错误：汉字库目录不存在！\n');
else
    processTemplateDir(hanziDir, 21);
end

% ========== 处理字符库 ==========
charDir = fullfile(baseDir, '车牌字符库');
fprintf('\n[2/2] 处理字符库: %s\n', charDir);

if ~exist(charDir, 'dir')
    fprintf('  错误：字符库目录不存在！\n');
else
    processTemplateDir(charDir, 34);
end

fprintf('\n========================================\n');
fprintf('  规范化完成！请重新运行 main.m\n');
fprintf('========================================\n');
end

function processTemplateDir(templateDir, expectedCount)
% 处理单个模板目录

% 1. 删除重复的 *(1).jpg 文件
files = dir(fullfile(templateDir, '*.jpg'));
dupCount = 0;
for i = 1:length(files)
    if ~isempty(strfind(files(i).name, '(1)'))
        delete(fullfile(templateDir, files(i).name));
        dupCount = dupCount + 1;
    end
end
if dupCount > 0
    fprintf('  已删除 %d 个重复文件\n', dupCount);
end

% 2. 重新获取文件列表
files = dir(fullfile(templateDir, '*.jpg'));
fprintf('  剩余 %d 个文件\n', length(files));

% 3. 逐个处理模板
fixedCount = 0;
invertedCount = 0;
errorCount = 0;

for i = 1:length(files)
    fname = files(i).name;
    % 跳过残留的重复文件
    if ~isempty(strfind(fname, '(1)'))
        continue;
    end

    fpath = fullfile(templateDir, fname);

    try
        % 读取图片
        img = imread(fpath);

        % 转为灰度
        if size(img, 3) == 3
            img = rgb2gray(img);
        end

        % 统一尺寸
        if ~isequal(size(img), [40, 20])
            img = imresize(img, [40, 20], 'nearest');
        end

        % 转为二值图像（Otsu自动阈值）
        % 使用 im2bw 兼容旧版，或用 imbinarize
        try
            bw = imbinarize(img);
        catch
            level = graythresh(img);
            bw = im2bw(img, level);
        end

        % 检测并修正颜色：确保是白字黑底
        % 白字黑底：字符是白色(1)，背景是黑色(0)，白色像素应该较少（约20-40%）
        % 黑字白底：字符是黑色(0)，背景是白色(1)，白色像素应该较多（约60-80%）
        whiteRatio = sum(bw(:)) / numel(bw);
        
        % 判断标准：如果白色像素占比超过50%，说明是黑字白底，需要反转
        if whiteRatio > 0.5
            % 黑字白底 → 反转为白字黑底
            bw = ~bw;
            invertedCount = invertedCount + 1;
            fprintf('    反转: %s (白像素占比 %.0f%%) → 白字黑底\n', fname, whiteRatio*100);
        else
            % 已经是白字黑底，检查是否合理（白色像素应在15%-45%之间）
            if whiteRatio < 0.1 || whiteRatio > 0.5
                fprintf('    警告: %s 白像素占比 %.0f%%，可能模板有问题\n', fname, whiteRatio*100);
            end
        end

        % 确保是 logical 类型
        bw = logical(bw);

        % 保存为 JPG（覆盖原文件）
        imwrite(bw, fpath, 'JPEG', 'Quality', 95);
        fixedCount = fixedCount + 1;

    catch e
        fprintf('    错误: %s - %s\n', fname, e.message);
        errorCount = errorCount + 1;
    end
end

fprintf('  处理完成: %d 个模板, %d 个被反转, %d 个错误\n', ...
    fixedCount, invertedCount, errorCount);

% 4. 验证
validFiles = dir(fullfile(templateDir, '*.jpg'));
validCount = 0;
for i = 1:length(validFiles)
    if isempty(strfind(validFiles(i).name, '(1)'))
        validCount = validCount + 1;
    end
end
if validCount == expectedCount
    fprintf('  ✓ 模板数量正确 (%d)\n', validCount);
else
    fprintf('  ! 模板数量: %d (期望 %d)\n', validCount, expectedCount);
end

% 5. 抽样检查颜色一致性
sampleFiles = dir(fullfile(templateDir, '*.jpg'));
checkedConsistent = 0;
inconsistentFound = 0;
whiteRatios = [];
for i = 1:length(sampleFiles)
    if isempty(strfind(sampleFiles(i).name, '(1)'))
        try
            img = imread(fullfile(templateDir, sampleFiles(i).name));
            if size(img, 3) == 3
                img = rgb2gray(img);
            end
            if islogical(img)
                wr = sum(img(:)) / numel(img);
            else
                wr = sum(img(:) > 128) / numel(img);
            end
            whiteRatios = [whiteRatios, wr];
            if wr > 0.5
                inconsistentFound = inconsistentFound + 1;
                fprintf('    ! 颜色不一致: %s (白像素 %.0f%%)\n', sampleFiles(i).name, wr*100);
            end
            checkedConsistent = checkedConsistent + 1;
        catch
        end
    end
end
if ~isempty(whiteRatios)
    fprintf('  白像素占比范围: %.0f%% ~ %.0f%% (均值 %.0f%%)\n', ...
        min(whiteRatios)*100, max(whiteRatios)*100, mean(whiteRatios)*100);
end
if inconsistentFound == 0
    fprintf('  ✓ 所有模板颜色一致（白字黑底）\n');
else
    fprintf('  ! 仍有 %d 个模板颜色不一致\n', inconsistentFound);
end
end
