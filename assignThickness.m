function assignThickness(src)
% Function used for the callback from the thickness selection w. buttons.
valNum = str2double(strrep(src.String,' nm',''));
assignin('base','hAnchors', valNum);
uiresume(gcbf);
end