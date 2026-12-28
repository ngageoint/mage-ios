import MaterialComponents
import UIKit

@objcMembers
class LocationFilterTableViewController: UITableViewController {

    var timeFilter: TimeFilterType = .all
    var customTimeUnit: TimeUnit = .hours
    var customTimeNumber: Int = 0
    var isPopover = false

    @IBOutlet weak var customLabel: UILabel!
    @IBOutlet weak var customDescription: UILabel!
    @IBOutlet weak var lastLabel: UILabel!
    @IBOutlet weak var periodSegmentedControl: UISegmentedControl!
    @IBOutlet weak var timeNumberTextField: UITextField!

    var scheme: MDCContainerScheming?

    func applyTheme(withContainerScheme containerScheme: MDCContainerScheming?) {
        if let containerScheme {
            scheme = containerScheme
        }

        guard let scheme else { return }

        view.backgroundColor = scheme.colorScheme.backgroundColor
        tableView.backgroundColor = scheme.colorScheme.backgroundColor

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

        tableView.reloadData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        timeFilter = TimeFilter.getLocationTimeFilter()
        customTimeUnit = TimeFilter.getLocationCustomTimeFilterUnit()
        customTimeNumber = TimeFilter.getLocationCustomTimeFilterNumber()

        applyTheme(withContainerScheme: scheme)
    }

    // MARK: - Table view data source

    override func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let cell = super.tableView(tableView, cellForRowAt: indexPath)

        cell.accessoryType = Int(timeFilter.rawValue) == indexPath.row ? .checkmark : .none

        if let scheme {
            cell.textLabel?.textColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.87)
            cell.detailTextLabel?.textColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.6)
            cell.backgroundColor = scheme.colorScheme.surfaceColor
            cell.tintColor = scheme.colorScheme.primaryColorVariant
        }

        if indexPath.row == 5 {
            let timeUnitControl = cell.viewWithTag(300) as! UISegmentedControl
            let timeNumberField = cell.viewWithTag(200) as! UITextField

            timeUnitControl.selectedSegmentIndex = Int(customTimeUnit.rawValue)
            timeNumberField.text = "\(customTimeNumber)"
        }

        return cell
    }

    override func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        let cell = super.tableView(tableView, cellForRowAt: indexPath)
        let selectedCell = super.tableView(
            tableView,
            cellForRowAt: IndexPath(row: Int(timeFilter.rawValue), section: 0)
        )

        selectedCell.accessoryType = .none
        cell.accessoryType = .checkmark

        timeFilter = TimeFilterType(rawValue: UInt(indexPath.row))!

        applyFilter()

        tableView.beginUpdates()
        tableView.endUpdates()
    }

    override func tableView(
        _ tableView: UITableView,
        viewForHeaderInSection section: Int
    ) -> UIView? {
        let name = self.tableView(tableView, titleForHeaderInSection: section)
        return ObservationTableHeaderView(name: name, andScheme: scheme)
    }

    override func tableView(
        _ tableView: UITableView,
        heightForRowAt indexPath: IndexPath
    ) -> CGFloat {
        if indexPath.row == 5 && timeFilter == .custom {
            return 88.0
        }

        return UITableView.automaticDimension
    }

    // MARK: - Filtering

    func applyFilter() {
        if TimeFilter.getLocationTimeFilter() != timeFilter {
            TimeFilter.setLocationTimeFilter(timeFilter)
        }

        if TimeFilter.getLocationCustomTimeFilterUnit() != customTimeUnit {
            TimeFilter.setLocationCustomTimeFilterUnit(customTimeUnit)
        }

        if TimeFilter.getLocationCustomTimeFilterNumber() != customTimeNumber {
            TimeFilter.setLocationCustomTimeFilterNumber(customTimeNumber)
        }
    }

    @IBAction func customTimeNumberEdited(_ sender: Any) {
        let customTimeNumberField = sender as! UITextField
        customTimeNumber = Int(customTimeNumberField.text ?? "") ?? 0
        applyFilter()
    }

    @IBAction func customTimeUnitChanged(_ sender: Any) {
        let customTimeUnitControl = sender as! UISegmentedControl
        customTimeUnit = TimeUnit(rawValue: UInt(customTimeUnitControl.selectedSegmentIndex))!
        applyFilter()
    }

    @IBAction func onApplyFilterTapped(_ sender: Any) {
        applyFilter()

        if navigationController?.viewControllers.count == 1 {
            dismiss(animated: true)
        } else {
            navigationController?.popViewController(animated: true)
        }
    }
}
