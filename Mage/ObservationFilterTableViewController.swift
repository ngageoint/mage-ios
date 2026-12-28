import MaterialComponents
import UIKit

@objcMembers
public class ObservationFilterTableViewController: UITableViewController {

    private var timeFilter: TimeFilterType = .all
    private var importantFilter = false
    private var favoritesFilter = false
    private var customTimeUnit: TimeUnit = .hours
    private var customTimeNumber = 0
    private var isPopover = false

    @IBOutlet private weak var favoritesLabel: UILabel!
    @IBOutlet private weak var favoritesDescription: UILabel!
    @IBOutlet private weak var favoriteSwitch: UISwitch!

    @IBOutlet private weak var importantLabel: UILabel!
    @IBOutlet private weak var importantDescription: UILabel!
    @IBOutlet private weak var importantSwitch: UISwitch!

    @IBOutlet private weak var customLabel: UILabel!
    @IBOutlet private weak var customDescription: UILabel!
    @IBOutlet private weak var lastLabel: UILabel!

    @IBOutlet private weak var periodSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var timeNumberTextField: UITextField!

    private var scheme: MDCContainerScheming?

    public func applyTheme(withContainerScheme containerScheme: MDCContainerScheming?) {
        if let containerScheme {
            scheme = containerScheme
        }

        guard let scheme else {
            return
        }

        view.backgroundColor = scheme.colorScheme.backgroundColor
        tableView.backgroundColor = scheme.colorScheme.backgroundColor

        favoritesLabel.textColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.87)
        importantLabel.textColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.87)

        favoritesDescription.textColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.6)
        importantDescription.textColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.6)

        customLabel.textColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.87)
        customDescription.textColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.6)

        lastLabel.textColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.87)

        timeNumberTextField.textColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.87)
        timeNumberTextField.layer.borderWidth = 0.5
        timeNumberTextField.layer.borderColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.6).cgColor

        periodSegmentedControl.selectedSegmentTintColor = scheme.colorScheme.primaryColor

        periodSegmentedControl.setTitleTextAttributes(
            [
                .foregroundColor: scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.6)
            ],
            for: .normal
        )

        periodSegmentedControl.setTitleTextAttributes(
            [
                .foregroundColor: scheme.colorScheme.onPrimaryColor
            ],
            for: .selected
        )

        favoriteSwitch.onTintColor = scheme.colorScheme.primaryColorVariant
        importantSwitch.onTintColor = scheme.colorScheme.primaryColorVariant

        tableView.reloadData()
    }

    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        timeFilter = TimeFilter.getObservationTimeFilter()
        importantFilter = Observations.getImportantFilter()
        favoritesFilter = Observations.getFavoritesFilter()
        customTimeUnit = TimeFilter.getObservationCustomTimeFilterUnit()
        customTimeNumber = TimeFilter.getObservationCustomTimeFilterNumber()

        navigationController?.isNavigationBarHidden = false

        applyTheme(withContainerScheme: scheme)
    }

    // MARK: - Table view data source

    public override func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {

        let cell = super.tableView(tableView, cellForRowAt: indexPath)

        if let scheme {
            cell.textLabel?.textColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.87)
            cell.detailTextLabel?.textColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.6)
            cell.backgroundColor = scheme.colorScheme.surfaceColor
            cell.tintColor = scheme.colorScheme.primaryColorVariant
        }

        if indexPath.section == 0 {
            let switchControl = cell.viewWithTag(100) as! UISwitch

            switch indexPath.row {
            case 0:
                switchControl.setOn(favoritesFilter, animated: false)

            case 1:
                switchControl.setOn(importantFilter, animated: false)

            default:
                break
            }

            // TODO change important/fav filter switches

        } else if indexPath.section == 1 {
            cell.accessoryType =
                timeFilter.rawValue == indexPath.row
                ? .checkmark
                : .none

            if indexPath.row == 5 {
                let timeUnitControl = cell.viewWithTag(300) as! UISegmentedControl
                let timeNumberField = cell.viewWithTag(200) as! UITextField

                timeUnitControl.selectedSegmentIndex = Int(customTimeUnit.rawValue)
                timeNumberField.text = String(customTimeNumber)
            }
        }

        return cell
    }

    public override func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        let cell = super.tableView(tableView, cellForRowAt: indexPath)

        if indexPath.section == 1 {
            let selectedIndexPath = IndexPath(row: Int(timeFilter.rawValue), section: 1)

            let selectedCell = super.tableView(
                tableView,
                cellForRowAt: selectedIndexPath
            )

            selectedCell.accessoryType = .none
            cell.accessoryType = .checkmark

            timeFilter = TimeFilterType(rawValue: UInt(indexPath.row))!

            applyFilter()

            tableView.beginUpdates()
            tableView.endUpdates()
        }

        tableView.deselectRow(at: indexPath, animated: true)
    }

    public override func tableView(
        _ tableView: UITableView,
        viewForHeaderInSection section: Int
    ) -> UIView? {
        let name = tableView.dataSource?.tableView?(
            tableView,
            titleForHeaderInSection: section
        )

        return ObservationTableHeaderView(
            name: name,
            andScheme: scheme
        )
    }

    public override func tableView(
        _ tableView: UITableView,
        heightForHeaderInSection section: Int
    ) -> CGFloat {
        return 48.0
    }

    public override func tableView(
        _ tableView: UITableView,
        heightForFooterInSection section: Int
    ) -> CGFloat {
        return CGFloat.leastNormalMagnitude
    }

    public override func tableView(
        _ tableView: UITableView,
        heightForRowAt indexPath: IndexPath
    ) -> CGFloat {
        if indexPath.section == 1 && indexPath.row == 5 && timeFilter == .custom {
            return 88.0
        }

        return UITableView.automaticDimension
    }

    // MARK: - Filter

    private func applyFilter() {
        if TimeFilter.getObservationTimeFilter() != timeFilter {
            TimeFilter.setObservationTimeFilter(timeFilter)
        }

        if Observations.getImportantFilter() != importantFilter {
            Observations.setImportantFilter(importantFilter)
        }

        if Observations.getFavoritesFilter() != favoritesFilter {
            Observations.setFavoritesFilter(favoritesFilter)
        }

        if TimeFilter.getObservationCustomTimeFilterUnit() != customTimeUnit {
            TimeFilter.setObservationCustomTimeFilterUnit(customTimeUnit)
        }

        if TimeFilter.getObservationCustomTimeFilterNumber() != customTimeNumber {
            TimeFilter.setObservationCustomTimeFilterNumber(customTimeNumber)
        }
    }

    @IBAction private func customTimeNumberEdited(_ sender: Any) {
        let customTimeNumberField = sender as! UITextField

        customTimeNumber = (customTimeNumberField.text! as NSString).integerValue

        applyFilter()
    }

    @IBAction private func customTimeUnitChanged(_ sender: Any) {
        let customTimeUnitControl = sender as! UISegmentedControl

        customTimeUnit = TimeUnit(rawValue: UInt(customTimeUnitControl.selectedSegmentIndex))!

        applyFilter()
    }

    @IBAction private func onApplyFilterTapped(_ sender: Any) {
        applyFilter()

        if navigationController?.viewControllers.count == 1 {
            dismiss(animated: true)
        } else {
            navigationController?.popViewController(animated: true)
        }
    }

    @IBAction private func onFavoritesFilterChanged(_ sender: UISwitch) {
        favoritesFilter = sender.isOn
        applyFilter()
    }

    @IBAction private func onImportantFilterChanged(_ sender: UISwitch) {
        importantFilter = sender.isOn
        applyFilter()
    }
}
