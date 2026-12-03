classdef al_triggers
    %AL_TRIGGERS This class definition file specifies the 
    % properties and methods of a triggers object
    %
    %   A triggers object specifies trigger settings.
    
    % Properties of the triggers object
    % ---------------------------------
    
    properties
        
        sampleRate % sampling rate
        port % port code
        session % session number (serial-port handle, e.g., of the Brain Products TriggerBox)
        device % trigger hardware ('none', 'triggerbox', 'parallel'); used by cpOddballEEG version
        pulseDuration % duration of trigger pulse in s before port is reset to 0
        
    end
    
    % Methods of the triggers object
    % ------------------------------
    methods
        
        function self = al_triggers()
            % AL_TRIGGERS This class definition file specifies the 
            % properties and methods of a triggers object
            
            self.sampleRate = 500;
            self.port = hex2dec('E050');
            self.session = nan;
            self.device = 'none';
            self.pulseDuration = 0.005;
        end
    end
end