//
//  HealthKitManager.swift
//  HealthAIAssistant
//
//  Created by Claude
//

import Foundation
import HealthKit

class HealthKitManager: ObservableObject {
    private let healthStore = HKHealthStore()

    @Published var currentMetrics = HealthMetrics()
    @Published var weeklyMetrics: [HealthMetrics] = []
    @Published var isAuthorized = false
    @Published var errorMessage: String?

    // Tipi di dati da leggere da HealthKit
    private let healthDataTypes: Set<HKSampleType> = [
        HKQuantityType.quantityType(forIdentifier: .stepCount)!,
        HKQuantityType.quantityType(forIdentifier: .heartRate)!,
        HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!,
        HKQuantityType.quantityType(forIdentifier: .dietaryEnergyConsumed)!,
        HKQuantityType.quantityType(forIdentifier: .bodyMass)!,
        HKQuantityType.quantityType(forIdentifier: .bloodPressureSystolic)!,
        HKQuantityType.quantityType(forIdentifier: .bloodPressureDiastolic)!,
        HKQuantityType.quantityType(forIdentifier: .bloodGlucose)!,
        HKQuantityType.quantityType(forIdentifier: .vo2Max)!,
        HKCategoryType.categoryType(forIdentifier: .sleepAnalysis)!
    ]

    func requestAuthorization() {
        guard HKHealthStore.isHealthDataAvailable() else {
            errorMessage = "HealthKit non è disponibile su questo dispositivo"
            return
        }

        healthStore.requestAuthorization(toShare: [], read: healthDataTypes) { [weak self] success, error in
            DispatchQueue.main.async {
                self?.isAuthorized = success
                if let error = error {
                    self?.errorMessage = "Errore autorizzazione: \(error.localizedDescription)"
                } else if success {
                    self?.fetchAllHealthData()
                }
            }
        }
    }

    func fetchAllHealthData() {
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)

        // Fetch dati per oggi
        fetchSteps(from: startOfDay, to: now)
        fetchHeartRate(from: startOfDay, to: now)
        fetchSleepData(from: calendar.date(byAdding: .day, value: -1, to: startOfDay)!, to: now)
        fetchActiveEnergy(from: startOfDay, to: now)
        fetchDietaryCalories(from: startOfDay, to: now)
        fetchBodyMass()
        fetchBloodPressure()
        fetchBloodGlucose()
        fetchVO2Max()

        // Fetch dati settimanali
        if let weekAgo = calendar.date(byAdding: .day, value: -7, to: startOfDay) {
            fetchWeeklyData(from: weekAgo, to: now)
        }
    }

    private func fetchSteps(from startDate: Date, to endDate: Date) {
        guard let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return }

        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)

        let query = HKStatisticsQuery(quantityType: stepType, quantitySamplePredicate: predicate, options: .cumulativeSum) { [weak self] _, result, error in
            guard let result = result, let sum = result.sumQuantity() else {
                return
            }

            DispatchQueue.main.async {
                self?.currentMetrics.steps = sum.doubleValue(for: HKUnit.count())
            }
        }

        healthStore.execute(query)
    }

    private func fetchHeartRate(from startDate: Date, to endDate: Date) {
        guard let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate) else { return }

        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)

        let query = HKStatisticsQuery(quantityType: heartRateType, quantitySamplePredicate: predicate, options: .discreteAverage) { [weak self] _, result, error in
            guard let result = result, let average = result.averageQuantity() else {
                return
            }

            DispatchQueue.main.async {
                self?.currentMetrics.heartRate = average.doubleValue(for: HKUnit(from: "count/min"))
            }
        }

        healthStore.execute(query)
    }

    private func fetchSleepData(from startDate: Date, to endDate: Date) {
        guard let sleepType = HKCategoryType.categoryType(forIdentifier: .sleepAnalysis) else { return }

        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)

        let query = HKSampleQuery(sampleType: sleepType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { [weak self] _, samples, error in
            guard let samples = samples as? [HKCategorySample] else { return }

            var totalSleepTime: TimeInterval = 0

            for sample in samples {
                if sample.value == HKCategoryValueSleepAnalysis.asleep.rawValue ||
                   sample.value == HKCategoryValueSleepAnalysis.asleepCore.rawValue ||
                   sample.value == HKCategoryValueSleepAnalysis.asleepDeep.rawValue ||
                   sample.value == HKCategoryValueSleepAnalysis.asleepREM.rawValue {
                    totalSleepTime += sample.endDate.timeIntervalSince(sample.startDate)
                }
            }

            DispatchQueue.main.async {
                self?.currentMetrics.sleepHours = totalSleepTime / 3600.0
            }
        }

        healthStore.execute(query)
    }

    private func fetchActiveEnergy(from startDate: Date, to endDate: Date) {
        guard let energyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else { return }

        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)

        let query = HKStatisticsQuery(quantityType: energyType, quantitySamplePredicate: predicate, options: .cumulativeSum) { [weak self] _, result, error in
            guard let result = result, let sum = result.sumQuantity() else { return }

            DispatchQueue.main.async {
                self?.currentMetrics.activeEnergyBurned = sum.doubleValue(for: HKUnit.kilocalorie())
            }
        }

        healthStore.execute(query)
    }

    private func fetchDietaryCalories(from startDate: Date, to endDate: Date) {
        guard let calorieType = HKQuantityType.quantityType(forIdentifier: .dietaryEnergyConsumed) else { return }

        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)

        let query = HKStatisticsQuery(quantityType: calorieType, quantitySamplePredicate: predicate, options: .cumulativeSum) { [weak self] _, result, error in
            guard let result = result, let sum = result.sumQuantity() else { return }

            DispatchQueue.main.async {
                self?.currentMetrics.dietaryCalories = sum.doubleValue(for: HKUnit.kilocalorie())
            }
        }

        healthStore.execute(query)
    }

    private func fetchBodyMass() {
        guard let bodyMassType = HKQuantityType.quantityType(forIdentifier: .bodyMass) else { return }

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        let query = HKSampleQuery(sampleType: bodyMassType, predicate: nil, limit: 1, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
            guard let sample = samples?.first as? HKQuantitySample else { return }

            DispatchQueue.main.async {
                self?.currentMetrics.bodyMass = sample.quantity.doubleValue(for: HKUnit.gramUnit(with: .kilo))
            }
        }

        healthStore.execute(query)
    }

    private func fetchBloodPressure() {
        guard let systolicType = HKQuantityType.quantityType(forIdentifier: .bloodPressureSystolic),
              let diastolicType = HKQuantityType.quantityType(forIdentifier: .bloodPressureDiastolic) else { return }

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        let systolicQuery = HKSampleQuery(sampleType: systolicType, predicate: nil, limit: 1, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
            guard let sample = samples?.first as? HKQuantitySample else { return }

            DispatchQueue.main.async {
                self?.currentMetrics.bloodPressureSystolic = sample.quantity.doubleValue(for: HKUnit.millimeterOfMercury())
            }
        }

        let diastolicQuery = HKSampleQuery(sampleType: diastolicType, predicate: nil, limit: 1, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
            guard let sample = samples?.first as? HKQuantitySample else { return }

            DispatchQueue.main.async {
                self?.currentMetrics.bloodPressureDiastolic = sample.quantity.doubleValue(for: HKUnit.millimeterOfMercury())
            }
        }

        healthStore.execute(systolicQuery)
        healthStore.execute(diastolicQuery)
    }

    private func fetchBloodGlucose() {
        guard let glucoseType = HKQuantityType.quantityType(forIdentifier: .bloodGlucose) else { return }

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        let query = HKSampleQuery(sampleType: glucoseType, predicate: nil, limit: 1, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
            guard let sample = samples?.first as? HKQuantitySample else { return }

            DispatchQueue.main.async {
                self?.currentMetrics.bloodGlucose = sample.quantity.doubleValue(for: HKUnit(from: "mg/dL"))
            }
        }

        healthStore.execute(query)
    }

    private func fetchVO2Max() {
        guard let vo2MaxType = HKQuantityType.quantityType(forIdentifier: .vo2Max) else { return }

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        let query = HKSampleQuery(sampleType: vo2MaxType, predicate: nil, limit: 1, sortDescriptors: [sortDescriptor]) { [weak self] _, samples, error in
            guard let sample = samples?.first as? HKQuantitySample else { return }

            DispatchQueue.main.async {
                self?.currentMetrics.vo2Max = sample.quantity.doubleValue(for: HKUnit(from: "mL/(kg*min)"))
            }
        }

        healthStore.execute(query)
    }

    private func fetchWeeklyData(from startDate: Date, to endDate: Date) {
        let calendar = Calendar.current
        var currentDate = startDate
        var weeklyData: [HealthMetrics] = []

        while currentDate < endDate {
            let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) ?? endDate
            let metrics = HealthMetrics(date: currentDate)
            weeklyData.append(metrics)
            currentDate = nextDate
        }

        DispatchQueue.main.async {
            self.weeklyMetrics = weeklyData
        }
    }
}
