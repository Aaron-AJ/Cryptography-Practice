clear all; close all; clc;


coverImage = imread('baboon.png'); % The image in which the watermark will be embedded
watermarkImage = imread('DIP Icon.jpg');  % The watermark image (grayscale or RGB)
% Convert images to grayscale if they are RGB

if size(coverImage, 3) == 3
    coverImage = rgb2gray(coverImage);
end

if size(watermarkImage, 3) == 3
    watermarkImage = rgb2gray(watermarkImage);
end


%% Huffman Encoding Implementation
% This function implements Huffman encoding from scratch without using built-in libraries.
function [encodedData, huffmanCodes] = huffmanEncode(data)
    data = data(:);  % Ensure data is a column vector (flattening the matrix)
    
    % Count the frequency of each symbol (pixel value)
    frequencies = zeros(256, 1);  % Initialize frequency array for 256 possible pixel values
    for val = data'
        frequencies(val + 1) = frequencies(val + 1) + 1;  % Increment frequency of each pixel value
    end

    
    
    % Create a priority queue (min-heap) of nodes based on frequencies
    pq = [];
    for sym = 0:255
        if frequencies(sym + 1) > 0  % Only include symbols that appear in the data
            node = struct('symbol', sym, 'freq', frequencies(sym + 1), 'left', [], 'right', [], 'code', '');
            pq = [pq, node];  % Add the node to the priority queue
        end
    end
    
    % Build the Huffman tree
    while length(pq) > 1
        [~, sortIdx] = sort([pq.freq]);  % Sort nodes by frequency
        pq = pq(sortIdx);  % Sort nodes in ascending order based on frequency
        
        left = pq(1);  % Take two smallest nodes
        right = pq(2);
        
        % Create a parent node combining the two smallest nodes
        parent = struct('symbol', [], 'freq', left.freq + right.freq, 'left', left, 'right', right, 'code', '');
        
        % Remove the two nodes from the priority queue and add the parent
        pq = pq(3:end);
        pq = [pq, parent];
    end
    
    % Generate Huffman codes by traversing the tree
    huffmanCodes = cell(256, 1);
    generateCodes(pq, '');  % Start recursive generation of codes
    
    % Encode the data using the Huffman codes
    encodedData = '';
    for val = data'
        encodedData = [encodedData, huffmanCodes{val + 1}];  % Append the Huffman code for each symbol
    end

    % Recursive function to generate Huffman codes for each leaf node in the tree
    function generateCodes(node, currentCode)
        if isempty(node.left) && isempty(node.right)  % If it's a leaf node
            huffmanCodes{node.symbol + 1} = currentCode;  % Assign code to the symbol
            return;
        end
        if ~isempty(node.left)
            generateCodes(node.left, [currentCode, '0']);  % Traverse left with '0'
        end
        if ~isempty(node.right)
            generateCodes(node.right, [currentCode, '1']);  % Traverse right with '1'
        end
    end
end

%% Huffman Decoding Implementation
% This function implements Huffman decoding from scratch to decode the embedded watermark.
function decodedData = huffmanDecode(encodedData, huffmanCodes, originalSize)
    reverseDict = containers.Map();
    
    % Create a reverse dictionary mapping codes to their corresponding symbols
    for i = 1:256
        if ~isempty(huffmanCodes{i})
            reverseDict(huffmanCodes{i}) = i - 1;  % Reverse lookup for decoding
        end
    end
    
    % Decode the encoded data by matching codes to symbols
    decodedData = uint8([]);  % Initialize the decoded data as an empty array
    currentCode = '';  % Start with an empty current code
    
    for bit = encodedData  % Traverse the encoded binary stream
        currentCode = [currentCode, num2str(bit)];  % Add each bit to the current code
        if isKey(reverseDict, currentCode)  % If the current code matches a key in the reverse dictionary
            decodedData(end + 1) = reverseDict(currentCode);  % Add the corresponding symbol to the decoded data
            currentCode = '';  % Reset the current code for the next symbol
        end
    end
    
    % Reshape the decoded data to the original size of the watermark
    decodedData = reshape(decodedData, originalSize);
end

%% Modified Watermark Embedding Function - Horizontal Direction
function stegoImage = embedWatermark(coverImage, watermark)
    % Encode the watermark using Huffman encoding
    [encodedWatermark, ~] = huffmanEncode(watermark(:));
    
    % Convert the size of the encoded watermark to a 64-bit binary string
    watermarkSizeBits = dec2bin(length(encodedWatermark), 64);
    
    stegoImage = coverImage;  % Copy the cover image
    
    % Start from bottom right for size information
    lastRow = size(coverImage, 1);
    lastCol = size(coverImage, 2);
    
    % Embed the watermark size in the last row, right to left
    for i = 1:64
        col = lastCol - i + 1;  % Move from right to left
        row = lastRow;  % Stay in last row
        stegoImage(row, col) = bitset(stegoImage(row, col), 1, str2double(watermarkSizeBits(i)));
    end
    
    % Embed the encoded watermark starting from right to left, bottom to top
    currentRow = lastRow - 1;  % Start from second-to-last row
    currentCol = lastCol;  % Start from rightmost column
    
    for i = 1:length(encodedWatermark)
        stegoImage(currentRow, currentCol) = bitset(stegoImage(currentRow, currentCol), 1, str2double(encodedWatermark(i)));
        
        % Move to next position (right to left)
        currentCol = currentCol - 1;
        if currentCol < 1  % If we reach the left edge
            currentCol = lastCol;  % Move back to right edge
            currentRow = currentRow - 1;  % Move up one row
        end
    end
   
end

%% Modified Watermark Extraction Function - Bottom Right to Left Direction
function [extractedWatermark, huffmanCodes] = extractWatermark(stegoImage, originalSize, huffmanCodes)
    lastRow = size(stegoImage, 1);
    lastCol = size(stegoImage, 2);
    
    % Extract the watermark size from the last row (64 bits), right to left
    watermarkSizeBits = '';
    for i = 1:64
        col = lastCol - i + 1;  % Move from right to left
        watermarkSizeBits = [watermarkSizeBits, num2str(bitget(stegoImage(lastRow, col), 1))];
    end
    watermarkSize = bin2dec(watermarkSizeBits);
    
    watermarkSizeBits;
    
    % Extract the encoded watermark from right to left, bottom to top
    encodedWatermark = '';
    currentRow = lastRow - 1;  % Start from second-to-last row
    currentCol = lastCol;  % Start from rightmost column
    
    for i = 1:watermarkSize
        encodedWatermark(i) = num2str(bitget(stegoImage(currentRow, currentCol), 1));
        
        % Move to next position (right to left)
        currentCol = currentCol - 1;
        if currentCol < 1  % If we reach the left edge
            currentCol = lastCol;  % Move back to right edge
            currentRow = currentRow - 1;  % Move up one row
        end
    end
    
    % Decode the extracted watermark
    extractedWatermark = huffmanDecode(encodedWatermark, huffmanCodes, originalSize);
end
%% Main Watermarking Process
% Process the watermark image (grayscale or RGB) as a single entity
stegoImage = zeros(size(coverImage), 'uint8');
extractedWatermark = zeros(size(watermarkImage), 'uint8');

% Encode, embed, and extract the watermark for the watermark image
if size(watermarkImage, 3) == 1
    % For grayscale images
    [encodedWatermark, huffmanCodes] = huffmanEncode(watermarkImage);
    stegoImage = embedWatermark(coverImage, watermarkImage);
    [extractedWatermark, ~] = extractWatermark(stegoImage, size(watermarkImage), huffmanCodes);
else
    % For RGB images, handle each channel separately
    for RGBchannel = 1:3
        [encodedWatermark, huffmanCodes] = huffmanEncode(watermarkImage(:, :, RGBchannel));
        stegoImage(:, :, RGBchannel) = embedWatermark(coverImage(:, :, RGBchannel), watermarkImage(:, :, RGBchannel));
        [extractedWatermark(:, :, RGBchannel), ~] = extractWatermark(stegoImage(:, :, RGBchannel), size(watermarkImage(:, :, RGBchannel)), huffmanCodes);
    end
end

% Calculate PSNR
psnrValue = calculatePSNR(coverImage, stegoImage);

% Original display of results
figure('Name', 'Main Results');
subplot(1, 4, 1);
imshow(coverImage);
title('Original Cover Image');

subplot(1, 4, 2);
imshow(stegoImage);
title('Stego Image (Watermark Embedded)');

subplot(1, 4, 3);
imshow(extractedWatermark);
title(sprintf('Extracted Watermark\nPSNR = %.2f ', psnrValue));

subplot(1, 4, 4);
imshow(watermarkImage);
title('Original Watermark Image');

% Add visualization to verify bottom-right embedding
figure('Name', 'Embedding Pattern Visualization', 'Position', [100 100 1200 400]);

% Show difference image 
diffImage = abs(double(stegoImage) - double(coverImage)) * 50;  % Amplify differences

% Show full difference image
subplot(1, 2, 1);
imshow(diffImage, []);
title('Difference Image (Enhanced)');
colorbar;


lastRow = size(coverImage, 1);
lastCol = size(coverImage, 2);
zoomRows = lastRow-10:lastRow;  
zoomCols = lastCol-100:lastCol; 

subplot(1, 2, 2);
imshow(diffImage(zoomRows, zoomCols), [], 'InitialMagnification', 'fit');
title('Bottom Right Corner (Magnified)');
colorbar;


fprintf('Watermark Embedding Complete\n');
fprintf('PSNR: %.2f \n', psnrValue);

%% PSNR Calculation Function
% This function calculates the PSNR value between the original and reconstructed images
function psnrValue = calculatePSNR(original, reconstructed)
    mse = mean((double(original(:)) - double(reconstructed(:))).^2);  % Mean Squared Error (MSE)
    max_pixel = 255;  % Maximum pixel value for an 8-bit image
    
  
    if uint8(mse) == 0
          psnrValue = Inf;
    else
        psnrValue = 10 * log10((max_pixel^2) / mse);  % PSNR formula
    end
end

