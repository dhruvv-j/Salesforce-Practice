import { LightningElement, track } from 'lwc';
import saveInvestment from '@salesforce/apex/SIPController.saveInvestment';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import chartjs from '@salesforce/resourceUrl/chartjs';
import { loadScript } from 'lightning/platformResourceLoader';

export default class SipCalculator extends LightningElement {

    @track amount = 5000;
    @track rate = 6;
    @track years = 5;

    @track investedAmount = 0;
    @track returns = 0;
    @track totalValue = 0;

    mode = 'Lumpsum';
    chart;
    chartInitialized = false;

    connectedCallback() {
        this.calculate();
    }

    renderedCallback() {
    if (this.chartInitialized) return;

    this.chartInitialized = true;

    loadScript(this, chartjs)
        .then(() => {
            this.initChart();
            this.updateChart();
        })
        .catch(error => {
            console.error('Error loading ChartJS:', error);
        });
}

    // Toggle
    setLumpsum() {
        this.mode = 'Lumpsum';
        this.calculate();
    }

    setSip() {
        this.mode = 'SIP';
        this.calculate();
    }

    // Handlers
    handleAmountChange(e) {
        this.amount = parseFloat(e.target.value);
        this.calculate();
    }

    handleRateChange(e) {
        this.rate = parseFloat(e.target.value);
        this.calculate();
    }

    handleYearChange(e) {
        this.years = parseInt(e.target.value, 10);
        this.calculate();
    }

    // Calculation
    calculate() {

        // Validation
        if (this.amount < 500 || this.amount > 1000000) return;
        if (this.rate < 1 || this.rate > 30) return;
        if (this.years < 1 || this.years > 40) return;

        let r = this.rate / 100;
        let n = this.years;

        if (this.mode === 'Lumpsum') {
            this.investedAmount = this.amount;
            this.totalValue = this.amount * Math.pow((1 + r), n);
        } else {
            this.investedAmount = this.amount * 12 * n;
            this.totalValue = this.amount *
                ((Math.pow(1 + r, n) - 1) / r);
        }

        this.returns = this.totalValue - this.investedAmount;

        this.updateChart();
    }

    // Chart
    initChart() {
    const canvas = this.template.querySelector('canvas');

    if (!canvas) {
        console.error('Canvas not found');
        return;
    }

    const ctx = canvas.getContext('2d');

     window.ResizeObserver = window.ResizeObserver || function() {
        return {
            observe: () => {},
            unobserve: () => {},
            disconnect: () => {}
        };
    };

    // IMPORTANT: use window.Chart safely
    const ChartLib = window.Chart;

    if (!ChartLib) {
        console.error('ChartJS not loaded properly');
        return;
    }

    this.chart = new ChartLib(ctx, {
        type: 'doughnut',
        data: {
            labels: ['Invested Amount', 'Estimated Returns'],
            datasets: [{
                data: [this.investedAmount, this.returns],
                backgroundColor: ['#d3d3d3', '#4b6cff']
            }]
        },
        options: {
            responsive: true,
            plugins: {
                legend: {
                    position: 'bottom'
                }
            }
        }
    });
}
    updateChart() {
        if (!this.chart) return;

        this.chart.data.datasets[0].data = [
            this.investedAmount,
            this.returns
        ];
        this.chart.update();
    }

    // Save Record
    saveRecord() {
        saveInvestment({
            amount: this.amount,
            rate: this.rate,
            years: this.years,
            type: this.mode,
            investedAmount: this.investedAmount,
            estimatedReturn: this.returns,
            totalValue: this.totalValue
        })
        .then(() => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Investment saved successfully',
                    variant: 'success'
                })
            );
        })
        .catch(error => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: error.body.message,
                    variant: 'error'
                })
            );
        });
    }
}