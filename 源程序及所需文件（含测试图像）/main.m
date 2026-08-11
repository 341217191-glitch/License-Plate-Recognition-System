function main11()

    screen = get(0, 'ScreenSize');
    figW = 1400;
    figH = 900;
    figX = max(1, (screen(3) - figW) / 2);
    figY = max(1, (screen(4) - figH) / 2);

    C.BG         = [0.935 0.945 0.965];
    C.HEADER_BG  = [0.18 0.28 0.42];
    C.ACCENT     = [0.22 0.52 0.76];
    C.BTN_BLUE   = [0.26 0.52 0.76];
    C.GREEN      = [0.18 0.65 0.36];
    C.AMBER      = [0.92 0.55 0.00];
    C.RED        = [0.84 0.25 0.22];
    C.WHITE      = [1.00 1.00 1.00];
    C.GRAY       = [0.48 0.52 0.58];
    C.AXES_BG    = [1.00 1.00 1.00];
    C.AXES_BD    = [0.25 0.28 0.35];
    C.INPUT_BG   = [0.96 0.97 0.98];
    C.DIVIDER    = [0.78 0.82 0.88];
    C.TITLE_TEXT = [0.15 0.18 0.26];

    hFig = figure('Name', '车牌识别系统 - License Plate Recognition', ...
                  'NumberTitle', 'off', ...
                  'Units', 'pixels', ...
                  'Position', [figX, figY, figW, figH], ...
                  'Color', C.BG, ...
                  'MenuBar', 'none', ...
                  'ToolBar', 'none', ...
                  'Resize', 'on', ...
                  'Tag', 'figure1');

    handles = struct();
    handles.figure1 = hFig;
    set(hFig, 'DefaultUicontrolFontName', 'Microsoft YaHei');

    uicontrol('Parent', hFig, 'Style', 'text', ...
        'String', '车牌智能识别系统  |  License Plate Recognition System', ...
        'Units', 'normalized', ...
        'Position', [0, 0.967, 1.0, 0.030], ...
        'FontSize', 13, 'FontWeight', 'bold', ...
        'ForegroundColor', C.WHITE, ...
        'BackgroundColor', C.HEADER_BG, ...
        'HorizontalAlignment', 'center');

    uicontrol('Parent', hFig, 'Style', 'text', ...
        'Units', 'normalized', ...
        'Position', [0, 0.964, 1.0, 0.003], ...
        'BackgroundColor', C.ACCENT);

    axW1 = 0.230;  axH1 = 0.200;
    axY1 = 0.740;

    handles.axes1 = create_axes_light(hFig, 0.018, axY1, axW1, axH1, '原始图像', C);
    handles.axes2 = create_axes_light(hFig, 0.265, axY1, axW1, axH1, '车牌定位', C);
    handles.axes3 = create_axes_light(hFig, 0.512, axY1, axW1, axH1, '校正图像', C);

    ax2W = 0.175;  ax2H = 0.175;
    ax2Y = 0.535;
    ax2X = [0.018, 0.212, 0.406, 0.600];

    handles.axes21 = create_axes_light(hFig, ax2X(1), ax2Y, ax2W, ax2H, '灰度图像', C);
    handles.axes22 = create_axes_light(hFig, ax2X(2), ax2Y, ax2W, ax2H, '二值化', C);
    handles.axes23 = create_axes_light(hFig, ax2X(3), ax2Y, ax2W, ax2H, '形态学', C);
    handles.axes24 = create_axes_light(hFig, ax2X(4), ax2Y, ax2W, ax2H, '去除边框', C);

    handles.axes4 = create_axes_light(hFig, 0.018, 0.310, 0.758, 0.190, '', C);

    charW = 0.075;  charH = 0.190;
    charY = 0.080;
    charGap = 0.088;
    maxChars = 8;

    for i = 1:maxChars
        cx = 0.018 + (i-1) * charGap;
        handles.(['axes' num2str(30+i)]) = create_axes_light(hFig, cx, charY, charW, charH, '', C);
    end

    handles.text_status = uicontrol('Parent', hFig, 'Style', 'text', ...
        'String', '就绪 | 选择图片后点击一键识别开始', ...
        'Units', 'normalized', ...
        'Position', [0.015, 0.012, 0.765, 0.020], ...
        'FontSize', 9, ...
        'ForegroundColor', C.GRAY, ...
        'BackgroundColor', C.BG, ...
        'HorizontalAlignment', 'left', ...
        'Tag', 'text_status');

    sbX = 0.792;  sbW = 0.200;
    sbPad = 0.015;
    btnX = sbX + sbPad;
    btnW = sbW - 2*sbPad;
    btnH = 0.045;

    handles.btn_select = uicontrol('Parent', hFig, 'Style', 'pushbutton', ...
        'String', '选择图片', ...
        'Units', 'normalized', ...
        'Position', [btnX, 0.855, btnW, btnH], ...
        'FontSize', 12, 'FontWeight', 'bold', ...
        'BackgroundColor', C.BTN_BLUE, ...
        'ForegroundColor', C.WHITE, ...
        'Tag', 'btn_select');

    handles.btn_recognize = uicontrol('Parent', hFig, 'Style', 'pushbutton', ...
        'String', '识别车牌', ...
        'Units', 'normalized', ...
        'Position', [btnX, 0.795, btnW, btnH], ...
        'FontSize', 12, 'FontWeight', 'bold', ...
        'BackgroundColor', C.BTN_BLUE, ...
        'ForegroundColor', C.WHITE, ...
        'Tag', 'btn_recognize');

    uicontrol('Parent', hFig, 'Style', 'text', ...
        'String', '识别结果', ...
        'Units', 'normalized', ...
        'Position', [btnX, 0.658, btnW, 0.020], ...
        'FontSize', 10, 'FontWeight', 'bold', ...
        'ForegroundColor', C.GRAY, ...
        'BackgroundColor', C.BG, ...
        'HorizontalAlignment', 'center');

    handles.text_result = uicontrol('Parent', hFig, 'Style', 'text', ...
        'String', '等待识别...', ...
        'Units', 'normalized', ...
        'Position', [btnX, 0.548, btnW, 0.080], ...
        'FontSize', 16, 'FontWeight', 'bold', ...
        'ForegroundColor', C.ACCENT, ...
        'BackgroundColor', [1 1 1], ...
        'HorizontalAlignment', 'center', ...
        'Tag', 'text_result');

    handles.btn_exit = uicontrol('Parent', hFig, 'Style', 'pushbutton', ...
        'String', '退出系统', ...
        'Units', 'normalized', ...
        'Position', [btnX, 0.018, btnW, btnH], ...
        'FontSize', 12, 'FontWeight', 'bold', ...
        'BackgroundColor', C.RED, ...
        'ForegroundColor', [1 1 1], ...
        'Callback', 'close(gcf)', ...
        'Tag', 'btn_exit');

    make_button_modern(handles.btn_recognize, C);
    make_button_modern(handles.btn_select, C);
    make_button_modern(handles.btn_exit, C);
    make_textbox_modern(handles.text_result, C);

    guidata(hFig, handles);

    set(handles.btn_recognize, 'Callback', {@btn_recognize_Callback, hFig});
    set(handles.btn_select,    'Callback', {@btn_select_Callback, hFig});

    setappdata(hFig, 'currentImage', []);
    setappdata(hFig, 'imagePath', '');
    setappdata(hFig, 'isSample', false);
    setappdata(hFig, 'lastResult', '');
end

function hAxes = create_axes_light(parent, x, y, w, h, title_str, C)
    hAxes = axes('Parent', parent, ...
                 'Units', 'normalized', ...
                 'Position', [x, y, w, h], ...
                 'Box', 'on', ...
                 'XTick', [], 'YTick', [], ...
                 'XTickLabel', '', 'YTickLabel', '', ...
                 'Color', C.AXES_BG, ...
                 'XColor', C.AXES_BD, ...
                 'YColor', C.AXES_BD, ...
                 'LineWidth', 1.2);
    if ~isempty(title_str)
        title(title_str, 'FontSize', 10, 'FontWeight', 'bold', 'Color', C.TITLE_TEXT);
    end
end

function create_arrow(parent, x, y, symbol, color, fontSize)
    uicontrol('Parent', parent, 'Style', 'text', ...
              'Units', 'normalized', ...
              'Position', [x, y, 0.020, 0.025], ...
              'String', symbol, ...
              'FontSize', fontSize, 'FontWeight', 'bold', ...
              'ForegroundColor', color, ...
              'BackgroundColor', [0.935 0.945 0.965]);
end

function make_button_modern(hBtn, C)
    try
        jBtn = findobj(hBtn, '-property', 'JavaPeer');
        if ~isempty(jBtn)
            jPeer = get(jBtn, 'JavaPeer');
            borderColor = java.awt.Color(C.DIVIDER(1), C.DIVIDER(2), C.DIVIDER(3));
            roundedBorder = javax.swing.border.LineBorder(borderColor, 1, true);
            jPeer.setBorder(roundedBorder);
            jPeer.setFocusPainted(false);
            jPeer.setOpaque(true);
            jPeer.setBorderPainted(true);
            jPeer.setContentAreaFilled(true);
        end
    catch
    end
end

function make_textbox_modern(hTxt, C)
    try
        jTxt = findobj(hTxt, '-property', 'JavaPeer');
        if ~isempty(jTxt)
            jPeer = get(jTxt, 'JavaPeer');
            borderColor = java.awt.Color(C.DIVIDER(1), C.DIVIDER(2), C.DIVIDER(3));
            roundedBorder = javax.swing.border.LineBorder(borderColor, 1, true);
            jPeer.setBorder(roundedBorder);
            jPeer.setOpaque(true);
        end
    catch
    end
end

function make_card_round(hCard, C)
    try
        jCard = findobj(hCard, '-property', 'JavaPeer');
        if ~isempty(jCard)
            jPeer = get(jCard, 'JavaPeer');
            borderColor = java.awt.Color(0.75, 0.82, 0.92);
            roundedBorder = javax.swing.border.LineBorder(borderColor, 1, true);
            emptyBorder = javax.swing.border.EmptyBorder(3, 3, 3, 3);
            compound = javax.swing.border.CompoundBorder(roundedBorder, emptyBorder);
            jPeer.setBorder(compound);
            jPeer.setOpaque(true);
        end
    catch
    end
end

function btn_select_Callback(~, ~, hFig)
    handles = guidata(hFig);

    [fn, pn] = uigetfile({'*.jpg;*.png;*.bmp', '图像文件 (*.jpg,*.png,*.bmp)'}, ...
                         '选择车牌图片');
    if isequal(fn, 0)
        set(handles.text_status, 'String', '取消选择');
        return;
    end

    image_path = fullfile(pn, fn);
    try
        I = imread(image_path);
    catch err
        set(handles.text_status, 'String', ['读取失败：' err.message]);
        errordlg(['图片加载失败：' err.message], '读取错误');
        return;
    end

    setappdata(hFig, 'currentImage', I);
    setappdata(hFig, 'imagePath', image_path);
    setappdata(hFig, 'isSample', false);

    axes(handles.axes1);
    imshow(I, 'Border', 'tight');
    title('原始图像');
    drawnow;

    set(handles.text_result, 'String', '图片已加载');
    set(handles.text_result, 'ForegroundColor', [0.290 0.565 0.851]);
    set(handles.text_status, 'String', ['已加载: ' fn]);

    clear_display(handles, false);
end

function btn_sample_Callback(~, ~, hFig)
    handles = guidata(hFig);

    sample_files = {'car1.jpg', 'car2.jpg', 'plate1.jpg', 'sample.jpg', '车牌.jpg'};
    sample_found = false;
    I = [];

    for i = 1:length(sample_files)
        if exist(sample_files{i}, 'file')
            try
                I = imread(sample_files{i});
                sample_found = true;
                set(handles.text_status, 'String', ['加载示例: ' sample_files{i}]);
                break;
            catch
                continue;
            end
        end
    end

    if ~sample_found
        set(handles.text_status, 'String', '未找到示例图片，请使用选择图片');
        warndlg('未找到示例图片文件，请点击选择图片按钮选择车牌图片！', '提示');
        return;
    end

    setappdata(hFig, 'currentImage', I);
    setappdata(hFig, 'imagePath', '示例图片');
    setappdata(hFig, 'isSample', true);

    axes(handles.axes1);
    imshow(I, 'Border', 'tight');
    title('原始图像（示例）');
    drawnow;

    set(handles.text_result, 'String', '示例已加载');
    set(handles.text_result, 'ForegroundColor', [0.290 0.565 0.851]);

    clear_display(handles, false);
end

function btn_recognize_Callback(~, ~, hFig)
    handles = guidata(hFig);

    I = getappdata(hFig, 'currentImage');

    if isempty(I)
        set(handles.text_status, 'String', '错误：请先选择图片！');
        set(handles.text_result, 'String', '请先选择图片');
        set(handles.text_result, 'ForegroundColor', [0.906 0.298 0.235]);
        warndlg('请先点击选择图片或示例图片加载车牌图片！', '提示');
        return;
    end

    set(handles.text_status, 'String', '正在识别中...');
    set(handles.text_result, 'String', '识别中...');
    set(handles.text_result, 'ForegroundColor', [0.953 0.612 0.071]);
    drawnow;

    try
        [picture, ~, ~] = image_segmentation(I);
        axes(handles.axes2);
        imshow(picture);
        title('车牌定位');

        [picture0, ~] = rando_bianhuan(picture);
        [picture1, angle_diff1, angle_diff3] = image_segmentation(picture0);

        if angle_diff1 < 122 && angle_diff3 < 155
            a = (angle_diff1 - 180) / abs(angle_diff1 - 180);
            tform = maketform('affine', [1 0 0; a*angle_diff1/406 1 0; 0 0 1]);
            picture2 = imtransform(picture1, tform);
        else
            picture2 = picture1;
        end

        [picture_1, angle_diff] = image_segmentation(picture2);
        axes(handles.axes3);
        imshow(picture_1);
        title('校正图像');

        HUI0 = rgb2gray(picture_1);
        HUI = medfilt2(HUI0, [3, 3]);
        axes(handles.axes21);
        imshow(HUI);
        title('灰度图像');

        plate_color = yanse_shibie(picture_1);
        if plate_color == 1
            I1 = im2bw(HUI, graythresh(HUI));
        else
            I1 = ~im2bw(HUI, graythresh(HUI));
        end

        SE = strel('square', 1);
        picture_2 = imerode(I1, SE);
        axes(handles.axes22);
        imshow(picture_2);
        title('二值化');

        picture_6 = xingtaixue(picture_2);
        axes(handles.axes23);
        imshow(picture_6);
        title('形态学');

        bw_0 = caijian(picture_6);
        SE = strel('square', 1);
        bw = imerode(bw_0, SE);
        axes(handles.axes24);
        imshow(bw);
        title('去除边框');

        [y, x] = size(bw);
        bw(:, x) = 1;
        bw(:, 1) = 1;
        a = sum(~bw);

        j = 1;
        m = 0;
        p = [];
        q = [];
        for i = 1:x-1
            if a(i) == 0 && a(i+1) ~= 0
                j = i;
            end
            if a(i) ~= 0 && a(i+1) == 0
                kk = i;
            else
                kk = 0;
            end
            if kk ~= 0
                m = m + 1;
                p(m) = j;
                q(m) = kk;
            end
        end

        for i = 1:m
            if p(i) < fix(x/10)
                p(i) = p(1);
            end
        end

        k = 1;
        gg = [];
        ggg = [];
        for i = 1:m
            if (q(i) - p(i)) > (fix(x/33))
                gg(k) = q(i);
                ggg(k) = p(i);
                k = k + 1;
            end
        end

        if plate_color == 3
            maxChars = 8;
        else
            maxChars = 7;
        end
        len = min(size(gg, 2), maxChars);
        image_cell = {};

        for ii = 1:len
            char_img = imresize(bw(:, ggg(ii):gg(ii)), [110, 55], 'bilinear');
            image_cell{ii} = mat2cell(char_img, [110 0], [55 0]);

            axes(handles.(['axes' num2str(30+ii)]));
            imshow(char_img);
        end

        for ii = len+1:maxChars
            axes(handles.(['axes' num2str(30+ii)]));
            cla;
            set(gca, 'XTick', [], 'YTick', []);
        end

        if len > 0
            recognized_text = zifu_shibie(image_cell);
        else
            recognized_text = '识别失败';
        end

        axes(handles.axes4);
        cla;
        set(gca, 'XTick', [], 'YTick', [], 'Color', [1.00 1.00 1.00]);
        text(0.5, 0.5, recognized_text, ...
             'HorizontalAlignment', 'center', ...
             'VerticalAlignment', 'middle', ...
             'FontSize', 28, ...
             'FontWeight', 'bold', ...
             'Color', [0.15 0.68 0.35]);

        set(handles.text_result, 'String', recognized_text);
        set(handles.text_result, 'ForegroundColor', [0.180 0.800 0.443]);
        set(handles.text_status, 'String', ['识别完成: ' recognized_text]);

        setappdata(hFig, 'lastResult', recognized_text);

    catch ME
        set(handles.text_result, 'String', ['错误: ' ME.message]);
        set(handles.text_result, 'ForegroundColor', [0.906 0.298 0.235]);
        set(handles.text_status, 'String', ['错误: ' ME.message]);
        errordlg(['识别失败: ' ME.message], '错误');
    end
end

function btn_clear_Callback(~, ~, hFig)
    handles = guidata(hFig);
    clear_display(handles, true);

    setappdata(hFig, 'currentImage', []);
    setappdata(hFig, 'imagePath', '');
    setappdata(hFig, 'lastResult', '');

    set(handles.text_result, 'String', '等待识别...');
    set(handles.text_result, 'ForegroundColor', [0.533 0.573 0.643]);
    set(handles.text_status, 'String', '已清空');
end

function clear_display(handles, clear_all)
    ax_list_other = [handles.axes2, handles.axes3, ...
                     handles.axes21, handles.axes22, handles.axes23, handles.axes24];
    for i = 1:8
        ax_list_other = [ax_list_other, handles.(['axes' num2str(30+i)])];
    end
    ax_list_other = [ax_list_other, handles.axes4];

    for ax = ax_list_other
        axes(ax);
        cla;
        set(gca, 'XTick', [], 'YTick', []);
        set(gca, 'Color', [1.00 1.00 1.00]);
    end

    if clear_all
        axes(handles.axes1);
        cla;
        title('原始图像');
        set(gca, 'Color', [1.00 1.00 1.00]);
    end

    titles_all = {'原始图像', '车牌定位', '校正图像', ...
                  '灰度图像', '二值化', '形态学', '去除边框'};
    ax_all = [handles.axes1, handles.axes2, handles.axes3, ...
              handles.axes21, handles.axes22, handles.axes23, handles.axes24];
    for i = 1:length(ax_all)
        axes(ax_all(i));
        title(titles_all{i});
    end

    for i = 1:8
        axes(handles.(['axes' num2str(30+i)]));
    end

    axes(handles.axes4);
    set(gca, 'Color', [1.00 1.00 1.00]);
end
