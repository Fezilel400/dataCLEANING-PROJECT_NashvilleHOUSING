Select * 
From portfolioProject.dbo.NashvilleHousing

--standardize sale date format
 select SaleDateConverted, convert(Date, saleDate)
 from portfolioProject..NashvilleHousing

 update portfolioProject..NashvilleHousing
 set SaleDate = convert(Date, saleDate)

 alter Table portfolioProject..NashvilleHousing
 add SaleDateConverted Date;
 
 update portfolioProject..NashvilleHousing
 set SaleDateConverted = convert(Date, saleDate)

 --populate property Address data

 select *
 from portfolioProject..NashvilleHousing
 --where PropertyAddress is null
 order by ParcelID

  select a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, isnull(a.PropertyAddress,b.PropertyAddress)
 from portfolioProject..NashvilleHousing a
 join portfolioProject..NashvilleHousing b
 on a.ParcelID = b.ParcelID
 and a.[UniqueID ] <> b.[UniqueID ]
 where a.PropertyAddress is null

 update a
 set propertyAddress = isnull(a.PropertyAddress,b.PropertyAddress)
  from portfolioProject..NashvilleHousing a
 join portfolioProject..NashvilleHousing b
 on a.ParcelID = b.ParcelID
 and a.[UniqueID ] <> b.[UniqueID ]
where a.PropertyAddress is null

--breaking out address into individual coloums(address, city, state)

 select PropertyAddress
 from portfolioProject..NashvilleHousing


 select 
 SUBSTRING(PropertyAddress, 1 ,CHARINDEX(',', PropertyAddress)-1) as Address 
,SUBSTRING(PropertyAddress,CHARINDEX(',', PropertyAddress)+1,len(propertyAddress)) as City
 from portfolioProject..NashvilleHousing

 alter Table portfolioProject..NashvilleHousing
 add PropertySplitAddress nvarchar(255);

 update portfolioProject..NashvilleHousing
 set PropertySplitAddress =  SUBSTRING(PropertyAddress, 1 ,CHARINDEX(',', PropertyAddress)-1)
 

 alter Table portfolioProject..NashvilleHousing
 add PropertySplitCity nvarchar(255);

 update portfolioProject..NashvilleHousing
 set PropertySplitCity = SUBSTRING(PropertyAddress,CHARINDEX(',', PropertyAddress)+1,len(propertyAddress))

  select*
 from portfolioProject..NashvilleHousing


 select OwnerAddress
 from portfolioProject..NashvilleHousing

 select 
 PARSENAME(REPLACE(OwnerAddress,',','.'),3) 
,PARSENAME(REPLACE(OwnerAddress,',','.'),2)
,PARSENAME(REPLACE(OwnerAddress,',','.'),1)
from portfolioProject..NashvilleHousing

 alter Table portfolioProject..NashvilleHousing
 add OwnerSplitAddress nvarchar(255);

 update portfolioProject..NashvilleHousing
 set OwnerSplitAddress =  PARSENAME(REPLACE(OwnerAddress,',','.'),3) 

  alter Table portfolioProject..NashvilleHousing
 add OwnerSplitCity nvarchar(255);

 update portfolioProject..NashvilleHousing
 set OwnerSplitCity = PARSENAME(REPLACE(OwnerAddress,',','.'),2)

 alter Table portfolioProject..NashvilleHousing
 add OwnerSplitState nvarchar(255);

 update portfolioProject..NashvilleHousing
 set OwnerSplitState = PARSENAME(REPLACE(OwnerAddress,',','.'),1)

 -- change Y and N to Yes and No in "sold as Vacant" field

 select distinct SoldAsVacant, count(SoldAsVacant)
 from portfolioProject..NashvilleHousing
 group by SoldAsVacant
 order by 2

select SoldAsVacant
,case when SoldAsVacant = 'Y' then 'Yes'
      when SoldAsVacant = 'N' then 'No'
      else SoldAsVacant
      end
from portfolioProject..NashvilleHousing

update portfolioProject..NashvilleHousing
set SoldAsVacant = case when SoldAsVacant = 'Y' then 'Yes'
      when SoldAsVacant = 'N' then 'No'
      else SoldAsVacant
      end

-- Remove duplicates
with RowNumCTE as (
select *
  ,ROW_NUMBER() over (
  partition by parcelID,
               PropertyAddress,
               SalePrice,
               SaleDate,
               legalReference
               order by 
               UniqueID
               ) ROW_NUM

from portfolioProject.dbo.NashvilleHousing
--order by ParcelID
)
select *
FROM RowNumCTE
where ROW_NUM > 1

-- delete unused columns


select *
from portfolioProject..NashvilleHousing

alter table portfolioProject..NashvilleHousing
drop column propertyAddress, TaxDistrict, OwnerAddress 

alter table portfolioProject..NashvilleHousing
drop column saleDate 