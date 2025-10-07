// Bowling Game JavaScript
class BowlingGame {
  constructor() {
    this.examples = {
      ten_pin: [
        [5, 3], [10], [4, 6], [7, 2], [10], [3, 7], [9, 1], [10], [6, 2], [8, 2, 5]
      ],
      candlepin: [
        [5, 3, 2], [10, 0, 0], [4, 6, 0], [7, 2, 1], [3, 4, 3], [2, 5, 2], [6, 3, 1], [8, 2, 0], [4, 4, 2], [7, 3, 0]
      ],
      duckpin: [
        [3, 4, 2], [10, 0, 0], [5, 5, 0], [6, 2, 1], [4, 6, 0], [7, 1, 0], [8, 1, 1], [2, 4, 3], [10, 0, 0], [6, 4, 2]
      ],
      no_tap: [
        [5, 3], [9], [4, 6], [7, 2], [9], [3, 7], [8, 1], [9], [6, 2], [9, 0, 5]
      ]
    };
    
    this.init();
  }

  init() {
    this.setupEventListeners();
    this.generateFrames();
  }

  setupEventListeners() {
    // Bowling type change
    document.getElementById('bowlingType').addEventListener('change', (e) => {
      this.generateFrames();
    });

    // Form submission
    document.getElementById('bowlingForm').addEventListener('submit', (e) => {
      e.preventDefault();
      this.calculateScore();
    });

    // Example buttons
    document.querySelectorAll('.example-btn').forEach(btn => {
      btn.addEventListener('click', (e) => {
        const type = e.target.dataset.type;
        this.loadExample(type);
      });
    });

    // Input validation - triggers on both input and change
    document.addEventListener('input', (e) => {
      if (e.target.type === 'number' && e.target.classList.contains('roll-input')) {
        this.validateInput(e.target);
      }
    });

    document.addEventListener('change', (e) => {
      if (e.target.type === 'number' && e.target.classList.contains('roll-input')) {
        this.validateInput(e.target);
      }
    });

    // Also validate when user leaves the field
    document.addEventListener('blur', (e) => {
      if (e.target.type === 'number' && e.target.classList.contains('roll-input')) {
        this.validateInput(e.target);
      }
    }, true);
  }

  generateFrames() {
    const bowlingTypeElement = document.getElementById('bowlingType');
    const frameContainer = document.getElementById('frameContainer');

    if (!bowlingTypeElement || !frameContainer) {
      return;
    }

    const bowlingType = bowlingTypeElement.value;
    frameContainer.innerHTML = '';

    const maxRolls = this.getMaxRolls(bowlingType);
    const maxFrames = 10;

    for (let i = 1; i <= maxFrames; i++) {
      const frameDiv = document.createElement('div');
      frameDiv.className = 'frame-input';
      frameDiv.innerHTML = `
        <h4 class="frame-title">Frame ${i}</h4>
        <div class="rolls-container">
          ${Array.from({length: maxRolls}, (_, j) => 
            `<input type="number" min="0" max="10" placeholder="Roll ${j + 1}" 
                    class="roll-input"
                    data-frame="${i}" data-roll="${j + 1}">`
          ).join('')}
        </div>
      `;
      frameContainer.appendChild(frameDiv);
    }
  }

  getMaxRolls(bowlingType) {
    switch(bowlingType) {
      case 'candlepin':
      case 'duckpin':
        return 3;
      default:
        return 2;
    }
  }

  loadExample(bowlingType) {
    document.getElementById('bowlingType').value = bowlingType;
    this.generateFrames();
    
    const exampleData = this.examples[bowlingType];
    const inputs = document.querySelectorAll('input[type="number"]');
    
    // Clear all inputs first
    inputs.forEach(input => input.value = '');
    
    // Fill with example data
    let inputIndex = 0;
    exampleData.forEach((frame, frameIndex) => {
      frame.forEach((roll, rollIndex) => {
        if (inputs[inputIndex + rollIndex]) {
          inputs[inputIndex + rollIndex].value = roll;
        }
      });
      inputIndex += this.getMaxRolls(bowlingType);
    });

    // Show success message
    this.showMessage('Example loaded successfully!', 'success');
  }

  validateInput(input) {
    const value = parseInt(input.value);
    const maxPins = 10;

    if (value < 0) {
      input.value = 0;
      return;
    } else if (value > maxPins) {
      input.value = maxPins;
      return;
    }

    // Additional validation: check frame total doesn't exceed 10
    const frameNumber = input.dataset.frame;
    const rollNumber = parseInt(input.dataset.roll);
    const frameInputs = document.querySelectorAll(`input[data-frame="${frameNumber}"]`);

    // Get current values for this frame
    let frameTotal = 0;
    let rollValues = [];

    frameInputs.forEach((rollInput, index) => {
      const rollValue = parseInt(rollInput.value) || 0;
      rollValues.push(rollValue);
      frameTotal += rollValue;
    });

    // Check if this is the 10th frame (special rules)
    const istenth = parseInt(frameNumber) === 10;

    if (!istenth) {
      // For frames 1-9: check if total exceeds 10 and not a strike
      const isStrike = rollValues[0] === 10;

      // If first roll is a strike, clear other rolls
      if (rollNumber === 1 && value === 10) {
        frameInputs.forEach((rollInput, index) => {
          if (index > 0) rollInput.value = '';
        });
      }
      // If first roll is not a strike but total exceeds 10
      else if (!isStrike && frameTotal > 10) {
        // Reset the current input to make total = 10
        const otherRollsTotal = frameTotal - value;
        const maxAllowed = 10 - otherRollsTotal;

        if (maxAllowed >= 0) {
          input.value = maxAllowed;
        } else {
          input.value = 0;
        }

        this.showMessage(`Frame ${frameNumber}: Total pins cannot exceed 10`, 'error');
        setTimeout(() => {
          document.getElementById('message').style.display = 'none';
        }, 2000);
      }
    } else {
      // Tenth frame has more complex rules
      this.validateTenthFrame(frameInputs, rollValues, rollNumber);
    }
  }

  validateTenthFrame(frameInputs, rollValues, currentRollIndex) {
    const [roll1, roll2, roll3] = rollValues;
    const currentRoll = currentRollIndex - 1; // Convert to 0-based index

    if (currentRoll === 1) { // Second roll
      // If first roll was not a strike, total of first two rolls can't exceed 10
      if (roll1 < 10 && (roll1 + roll2) > 10) {
        frameInputs[1].value = Math.max(0, 10 - roll1);
        this.showMessage('Tenth frame: First two rolls cannot total more than 10 unless first roll is a strike', 'error');
        setTimeout(() => {
          document.getElementById('message').style.display = 'none';
        }, 2000);
      }
    } else if (currentRoll === 2) { // Third roll
      // If second roll was not a strike and first+second < 10, third roll should be 0
      if (roll1 < 10 && roll2 < 10 && (roll1 + roll2) < 10) {
        frameInputs[2].value = 0;
        this.showMessage('Tenth frame: Third roll only allowed after strike or spare', 'error');
        setTimeout(() => {
          document.getElementById('message').style.display = 'none';
        }, 2000);
      }
      // If first roll was strike and second wasn't, third roll + second can't exceed 10
      else if (roll1 === 10 && roll2 < 10 && (roll2 + roll3) > 10) {
        frameInputs[2].value = Math.max(0, 10 - roll2);
        this.showMessage('Tenth frame: Second and third rolls cannot total more than 10', 'error');
        setTimeout(() => {
          document.getElementById('message').style.display = 'none';
        }, 2000);
      }
    }
  }

  collectFrameData() {
    const inputs = document.querySelectorAll('input[type="number"]');
    const frames = [];
    const maxRolls = this.getMaxRolls(document.getElementById('bowlingType').value);
    
    for (let i = 0; i < inputs.length; i += maxRolls) {
      const frame = [];
      for (let j = 0; j < maxRolls; j++) {
        const input = inputs[i + j];
        if (input && input.value !== '') {
          frame.push(parseInt(input.value));
        }
      }
      if (frame.length > 0) {
        frames.push(frame);
      }
    }
    
    return frames;
  }

  async calculateScore() {
    const bowlingType = document.getElementById('bowlingType').value;
    const frames = this.collectFrameData();
    
    if (frames.length === 0) {
      this.showMessage('Please enter at least one frame of data', 'error');
      return;
    }

    // Show loading state
    this.showLoading(true);

    try {
      // Call the real API
      const result = await this.callAPI(bowlingType, frames);
      
      if (result.error) {
        this.showMessage(result.error, 'error');
      } else {
        this.showResult(result.score, result.breakdown);
      }
    } catch (error) {
      this.showMessage('Error calculating score: ' + error.message, 'error');
    } finally {
      this.showLoading(false);
    }
  }

  async callAPI(bowlingType, frames) {
    const framesParam = encodeURIComponent(JSON.stringify(frames));
    const url = `/api/score?frames=${framesParam}&type=${bowlingType}`;

    const response = await fetch(url);
    const result = await response.json();
    
    // Debug logging
    console.log('API Response:', result);
    console.log('Breakdown data:', result.breakdown);
    
    return result;
  }

  showLoading(show) {
    const submitBtn = document.querySelector('button[type="submit"]');
    if (show) {
      submitBtn.innerHTML = '<div class="loading inline-block w-4 h-4 border-2 border-white border-t-transparent rounded-full"></div> Calculating...';
      submitBtn.disabled = true;
    } else {
      submitBtn.innerHTML = '🎯 Calculate Score';
      submitBtn.disabled = false;
    }
  }

  showMessage(message, type) {
    const messageDiv = document.getElementById('message');
    const resultDiv = document.getElementById('result');
    const icon = type === 'error' ? '❌' : '✅';
    messageDiv.innerHTML = `${icon} ${message}`;
    messageDiv.className = `message ${type}`;
    messageDiv.style.display = 'block';
    
    // Hide score result when showing error
    if (type === 'error') {
      resultDiv.classList.add('hidden');
    }
    
    // Auto-hide success messages
    if (type === 'success') {
      setTimeout(() => {
        messageDiv.style.display = 'none';
      }, 3000);
    }
  }

  showResult(score, breakdown) {
    // Hide any previous error messages
    const messageDiv = document.getElementById('message');
    messageDiv.style.display = 'none';
    
    document.getElementById('finalScore').textContent = score;
    
    let breakdownHtml = '<h4>Frame Breakdown:</h4>';
    if (Array.isArray(breakdown)) {
      breakdown.forEach((frameData, index) => {
        const frameNumber = frameData.frame || (index + 1);
        const frameScore = frameData.score || 0;
        const frameType = frameData.type || 'regular';
        const rolls = frameData.rolls ? frameData.rolls.join(', ') : '';
        breakdownHtml += `<span class="frame-score">F${frameNumber}: ${frameScore} (${frameType}) [${rolls}]</span>`;
      });
    } else {
      breakdownHtml += '<span class="frame-score">No breakdown data available</span>';
    }
    document.getElementById('scoreBreakdown').innerHTML = breakdownHtml;
    
    document.getElementById('result').classList.remove('hidden');
    document.getElementById('result').scrollIntoView({ behavior: 'smooth' });
  }
}

// Initialize the game when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
  new BowlingGame();
});

// Fallback initialization for older browsers or timing issues
window.addEventListener('load', () => {
  // Only initialize if no frames have been generated yet
  const frameContainer = document.getElementById('frameContainer');
  if (frameContainer && frameContainer.children.length === 0) {
    new BowlingGame();
  }
});
