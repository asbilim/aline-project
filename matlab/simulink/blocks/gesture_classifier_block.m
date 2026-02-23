function label = gesture_classifier_block(features)
%#codegen
% Stub for a MATLAB Function block inside Simulink representing the gesture
% classifier. Replace with generated code or actual model coefficients.
%
% Inputs:
%   features : vector of extracted features for one window (double or single)
% Output:
%   label    : uint8 class index

% Placeholder: always return class index 1.
label = uint8(1);

% NOTE: When integrating the exported classifier, convert this block to use
% the generated network parameters (e.g., via coder.const or persistent
% coefficients) so Embedded Coder can inline it efficiently.
end
