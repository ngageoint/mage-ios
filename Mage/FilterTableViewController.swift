import MaterialComponents
import UIKit

@objcMembers
class FilterTableViewController: UITableViewController {

    var isPopover = false
    var scheme: MDCContainerScheming?

    func applyTheme(withContainerScheme containerScheme: MDCContainerScheming?) {
        if let containerScheme {
            scheme = containerScheme
        }

        guard let scheme else { return }

        navigationController?.view.backgroundColor = scheme.colorScheme.backgroundColor
        view.backgroundColor = scheme.colorScheme.backgroundColor
        tableView.backgroundColor = scheme.colorScheme.backgroundColor

        tableView.reloadData()
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        preferredContentSize = CGSize(width: 340.0, height: 550.0)
    }

    @IBAction func backButtonPressed(_ sender: Any) {
        dismiss(animated: true)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        tableView.reloadData()
    }

    // MARK: - Table view data source

    override func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let cell = super.tableView(tableView, cellForRowAt: indexPath)

        var filterString = ""

        if indexPath.row == 0 {
            filterString = MageFilter.getFilterString()

            if filterString.isEmpty {
                filterString = "All"
            }
        } else if indexPath.row == 1 {
            filterString = MageFilter.getLocationFilterString()

            if filterString.isEmpty {
                filterString = "All"
            }
        }

        cell.detailTextLabel?.text = filterString

        if let scheme {
            cell.backgroundColor = scheme.colorScheme.surfaceColor
            cell.detailTextLabel?.textColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.6)
            cell.textLabel?.textColor = scheme.colorScheme.onSurfaceColor.withAlphaComponent(0.87)
        }

        return cell
    }

    override func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(at: indexPath, animated: false)
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if let observationFilterViewController = segue.destination as? ObservationFilterTableViewController {
            observationFilterViewController.applyTheme(withContainerScheme: scheme)
        }

        if let locationFilterViewController = segue.destination as? LocationFilterTableViewController {
            locationFilterViewController.applyTheme(withContainerScheme: scheme)
        }
    }
}
